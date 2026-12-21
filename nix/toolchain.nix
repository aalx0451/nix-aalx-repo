{
  pkgs,
  lib,
  spec,
  nix-llvm-ios6,
  sdk,
  system,
}:

let
  llvmOutputs = nix-llvm-ios6.packages.${system};
  llvmShell = nix-llvm-ios6.devShells.${system}.default;

  inherit (llvmOutputs)
    ios6-compiler-rt
    ios6-runtimes
    ;

  # Rebuild cctools-port with libLTO support from LLVM 22 without modifying nix-llvm-ios6.
  cctools-ios = llvmOutputs.cctools-ios.overrideAttrs (old: {
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [
      pkgs.llvmPackages_22.llvm.dev
    ];
    buildInputs = (old.buildInputs or [ ]) ++ [
      pkgs.llvmPackages_22.llvm.lib
    ];
    configureFlags = (old.configureFlags or [ ]) ++ [
      "--enable-lto-support"
      "--with-llvm-config=${pkgs.llvmPackages_22.llvm.dev}/bin/llvm-config"
    ];
  });

  ios-bintools = pkgs.symlinkJoin {
    name = "ios-bintools-lto";
    paths = [ cctools-ios ];
    postBuild = ''
      for tool in ar ranlib nm strip objcopy lipo install-name-tool otool libtool-darwin; do
        ln -sf "${llvmBinDir}/llvm-$tool" "$out/bin/llvm-$tool"
      done
      ln -sf "${spec.cctoolsTarget}-ld" "$out/bin/ld"
      ln -sf "${spec.cctoolsTarget}-as" "$out/bin/as"
    '';
    passthru.ld = "${ios-bintools}/bin/${spec.cctoolsTarget}-ld";
  };

  inherit (sdk) sdkRoot;
  ld = ios-bintools.ld;
  targetCC = llvmShell.TARGET_CC;
  targetCXX = llvmShell.TARGET_CXX;
  llvmBinDir = llvmShell.LLVM_TOOLS_BIN;

  baseCompileFlags = [
    "-target"
    spec.iosHostTriple
    "-arch"
    spec.iosArch
    "-miphoneos-version-min=${spec.iosMinVersion}"
    "-B${ios-bintools}/bin"
  ];

  baseLdFlags = [
    "--ld-path=${ld}"
    "-Wl,-segalign,0x4000"
    "-Wl,-lto_library,${pkgs.llvmPackages_22.llvm.lib}/lib/libLTO.so"
  ];

  libcxxCompileFlags = [
    "-D_LIBCPP_DISABLE_AVAILABILITY"
    "-nostdinc++"
    "-isystem"
    ios6-runtimes.includeDir
  ];

  libcxxLinkFlags = [
    "-nostdlib++"
  ];

  libcxxRuntimeLibs = [
    "${ios6-runtimes.libDir}/libc++.a"
    "${ios6-runtimes.libDir}/libc++abi.a"
  ];

  mkClangWrapper =
    {
      name,
      compiler,
      extraCompileFlags ? [ ],
      extraLinkFlags ? [ ],
      linkRuntimeLibs ? [ ],
    }:
    let
      compileArgs = lib.escapeShellArgs (baseCompileFlags ++ extraCompileFlags);
      linkArgs = lib.escapeShellArgs (baseLdFlags ++ extraLinkFlags);
      rtArgs = lib.escapeShellArgs (
        linkRuntimeLibs
        ++ [
          "-L${ios6-compiler-rt.libDir}"
          "-lclang_rt.ios"
        ]
      );
    in
    pkgs.writeShellScriptBin name ''
      sdk="''${IOS_SDK_PATH:-${lib.escapeShellArg "${sdkRoot}"}}"
      linking=1
      add_stdlib=1

      if [ "$#" -eq 1 ]; then
        case "$1" in
          -v|-V) linking=0 ;;
        esac
      fi

      for arg in "$@"; do
        case "$arg" in
          -c|-S|-E|-M|-MM|-fsyntax-only|--version|-dumpmachine|-dumpversion|-print-*)
            linking=0
            ;;
          -r|-Wl,-r|-nostdlib|-nodefaultlibs)
            add_stdlib=0
            ;;
        esac
      done

      if [ "$linking" -eq 0 ]; then
        exec ${lib.escapeShellArg compiler} ${compileArgs} -isysroot "$sdk" "$@"
      elif [ "$add_stdlib" -eq 1 ]; then
        exec ${lib.escapeShellArg compiler} ${compileArgs} -isysroot "$sdk" ${linkArgs} "-Wl,-syslibroot,$sdk" "$@" ${rtArgs}
      else
        exec ${lib.escapeShellArg compiler} ${compileArgs} -isysroot "$sdk" ${linkArgs} "-Wl,-syslibroot,$sdk" "$@"
      fi
    '';

  crossCCDrv = mkClangWrapper {
    name = "${spec.iosHostTriple}-clang";
    compiler = targetCC;
  };

  crossCXXDrv = mkClangWrapper {
    name = "${spec.iosHostTriple}-clang++";
    compiler = targetCXX;
    extraCompileFlags = libcxxCompileFlags;
    extraLinkFlags = libcxxLinkFlags;
    linkRuntimeLibs = libcxxRuntimeLibs;
  };

  crossCC = "${crossCCDrv}/bin/${spec.iosHostTriple}-clang";
  crossCXX = "${crossCXXDrv}/bin/${spec.iosHostTriple}-clang++";

  mkCrossBin =
    {
      name,
      includeCxx ? false,
    }:
    pkgs.runCommand name { } ''
      mkdir -p "$out/bin"
      for prefix in "${spec.iosHostTriple}" "${spec.cctoolsTarget}"; do
        ln -s "${crossCC}" "$out/bin/$prefix-clang"
        ln -s "${crossCC}" "$out/bin/$prefix-cc"
        ${lib.optionalString includeCxx ''
          ln -s "${crossCXX}" "$out/bin/$prefix-clang++"
          ln -s "${crossCXX}" "$out/bin/$prefix-c++"
        ''}
        ln -s "${ld}" "$out/bin/$prefix-ld"
        ln -s "${ios-bintools}/bin/${spec.cctoolsTarget}-as" "$out/bin/$prefix-as"

        for tool in ar ranlib nm strip objcopy lipo install-name-tool otool libtool-darwin; do
          if [ -e "${llvmBinDir}/llvm-$tool" ]; then
            ln -s "${llvmBinDir}/llvm-$tool" "$out/bin/$prefix-$tool"
          fi
        done
      done
    '';

  crossBinC = mkCrossBin {
    name = "ios6-cross-bin-c";
    includeCxx = false;
  };

  crossBinCxx = mkCrossBin {
    name = "ios6-cross-bin-cxx";
    includeCxx = true;
  };

  mkCmakeToolchain =
    {
      name,
      sdkPath ? sdkRoot,
      extraRootPaths ? [ ],
      useLibcxx ? false,
    }:
    let
      extraCxxFlags = lib.optionals useLibcxx libcxxCompileFlags;
      extraLinkerFlags = lib.optionals useLibcxx (libcxxLinkFlags ++ libcxxRuntimeLibs);
      sdkCompileFlags = baseCompileFlags ++ [
        "-isysroot"
        sdkPath
      ];
      sdkLdFlags = baseLdFlags ++ [ "-Wl,-syslibroot,${sdkPath}" ];
      commonFlags = lib.concatStringsSep " " (map lib.escapeShellArg sdkCompileFlags);
      cxxFlags = lib.concatStringsSep " " (map lib.escapeShellArg (sdkCompileFlags ++ extraCxxFlags));
      linkerFlags = lib.concatStringsSep " " (
        map lib.escapeShellArg (
          sdkLdFlags
          ++ extraLinkerFlags
          ++ [
            "-L${ios6-compiler-rt.libDir}"
            "-lclang_rt.ios"
          ]
        )
      );
      findRootPaths = lib.concatStringsSep ";" ([ sdkPath ] ++ extraRootPaths);
      prefixPaths = lib.concatStringsSep ";" extraRootPaths;
    in
    pkgs.writeText "toolchain-${name}.cmake" ''
      set(CMAKE_SYSTEM_NAME Darwin)
      set(CMAKE_SYSTEM_PROCESSOR arm)

      set(CMAKE_SYSROOT "${sdkPath}")
      set(CMAKE_OSX_SYSROOT "${sdkPath}")

      set(CMAKE_C_COMPILER "${targetCC}")
      set(CMAKE_CXX_COMPILER "${targetCXX}")

      set(CMAKE_AR "${llvmBinDir}/llvm-ar" CACHE FILEPATH "Archiver")
      set(CMAKE_RANLIB "${llvmBinDir}/llvm-ranlib" CACHE FILEPATH "Ranlib")
      set(CMAKE_NM "${llvmBinDir}/llvm-nm" CACHE FILEPATH "NM")
      set(CMAKE_STRIP "${llvmBinDir}/llvm-strip" CACHE FILEPATH "Strip")
      set(CMAKE_LIPO "${llvmBinDir}/llvm-lipo" CACHE FILEPATH "Lipo")
      set(CMAKE_INSTALL_NAME_TOOL "${llvmBinDir}/llvm-install-name-tool" CACHE FILEPATH "Install name tool")
      set(CMAKE_LINKER "${ld}" CACHE FILEPATH "Linker")

      set(CMAKE_C_FLAGS_INIT "${commonFlags}")
      set(CMAKE_CXX_FLAGS_INIT "${cxxFlags}")
      set(CMAKE_EXE_LINKER_FLAGS_INIT "${linkerFlags}")
      set(CMAKE_SHARED_LINKER_FLAGS_INIT "${linkerFlags}")
      set(CMAKE_MODULE_LINKER_FLAGS_INIT "${linkerFlags}")

      set(CMAKE_FIND_ROOT_PATH "${findRootPaths}")
      ${lib.optionalString (extraRootPaths != [ ]) ''
        set(CMAKE_PREFIX_PATH "${prefixPaths}")
      ''}
      set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
      set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
      set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
      set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

      set(CMAKE_C_COMPILER_TARGET "${spec.iosHostTriple}")
      set(CMAKE_CXX_COMPILER_TARGET "${spec.iosHostTriple}")
      set(CMAKE_ASM_COMPILER_TARGET "${spec.iosHostTriple}")
    '';

  cmakeToolchainC = mkCmakeToolchain { name = "ios6-c"; };
  cmakeToolchainCxx = mkCmakeToolchain {
    name = "ios6-cxx";
    useLibcxx = true;
  };

  crossToolsC = [
    crossBinC
    ios-bintools
    pkgs.ldid
    pkgs.python3
  ];

  crossToolsCxx = [
    crossBinCxx
    ios-bintools
    pkgs.ldid
    pkgs.python3
  ];
in
{
  inherit
    ios-bintools
    ios6-compiler-rt
    ios6-runtimes
    sdkRoot
    ld
    targetCC
    targetCXX
    llvmBinDir
    crossCC
    crossCXX
    crossToolsC
    crossToolsCxx
    mkCmakeToolchain
    cmakeToolchainC
    cmakeToolchainCxx
    ;
  crossTools = crossToolsCxx;
  signMachO = ./sign-macho.py;
}
