{
  lib,
  pkgs,
  spec,
  sdk,
  toolchain,
  mkDeb,
}:

let
  collectTargetDeps =
    deps:
    let
      expand = dep: [ dep ] ++ (dep.passthru.targetDeps or [ ]);
    in
    lib.unique (lib.concatMap expand deps);

  normalizeDepends =
    value:
    if value == null || value == "" || value == [ ] then
      [ ]
    else if builtins.isList value then
      value
    else
      lib.filter (s: s != "") (map lib.trim (lib.splitString "," value));

  mergeFlags = envVal: extra: lib.concatStringsSep " " (lib.optional (envVal != "") envVal ++ extra);
in
arg:
pkgs.stdenvNoCC.mkDerivation (
  finalAttrs:
  let
    raw = if builtins.isFunction arg then arg finalAttrs else arg;

    prefix = raw.prefix or spec.defaultPrefix;
    revision = raw.revision or null;
    buildSystem = raw.buildSystem or "generic";
    extraNativeBuildInputs = raw.nativeBuildInputs or [ ];
    targetDeps = raw.targetDeps or [ ];
    runtimeDeps = raw.runtimeDeps or [ ];
    useLibcxx = raw.useLibcxx or false;
    isPresentInSharedCache = raw.isPresentInSharedCache or false;
    isLibrary = raw.isLibrary or isPresentInSharedCache;
    sharedCacheLibs = raw.sharedCacheLibs or [ ];
    stripMachO = raw.stripMachO or true;
    signMachO = raw.signMachO or true;
    splitDev = raw.splitDev or (isLibrary || isPresentInSharedCache);
    splitLib = raw.splitLib or false;
    devPaths = raw.devPaths or [ ];
    libPaths = raw.libPaths or [ ];
    libPackageName = raw.libPackageName or null;
    devPackageName = raw.devPackageName or null;
    libPriority = raw.libPriority or null;
    libProvides = raw.libProvides or [ ];
    libReplaces = raw.libReplaces or [ ];
    defaultOptFlags =
      if isLibrary then
        [ "-O3" ]
      else
        [
          "-O3"
          "-flto=full"
          "-fvisibility=hidden"
        ];
    defaultLdFlags =
      (
        if isLibrary then
          [ ]
        else
          [
            "-flto=full"
            "-Wl,-dead_strip"
          ]
      )
      ++ lib.optional (prefix != "/usr") "-Wl,-rpath,${prefix}/lib";
    cppflags = raw.cppflags or [ ];
    cflags = defaultOptFlags ++ (raw.cflags or [ ]);
    cxxflags = defaultOptFlags ++ (raw.cxxflags or [ ]);
    ldflags = defaultLdFlags ++ (raw.ldflags or [ ]);
    cmakeFlags = raw.cmakeFlags or [ ];
    debian = raw.debian or { };
    userPassthru = raw.passthru or { };
    userMeta = raw.meta or { };
    userEnv = raw.env or { };

    cleanArgs = removeAttrs raw [
      "revision"
      "prefix"
      "buildSystem"
      "nativeBuildInputs"
      "targetDeps"
      "runtimeDeps"
      "useLibcxx"
      "isLibrary"
      "isPresentInSharedCache"
      "sharedCacheLibs"
      "stripMachO"
      "signMachO"
      "splitDev"
      "splitLib"
      "devPaths"
      "libPaths"
      "libPackageName"
      "devPackageName"
      "libPriority"
      "libProvides"
      "libReplaces"
      "cppflags"
      "cflags"
      "cxxflags"
      "ldflags"
      "cmakeFlags"
      "debian"
      "passthru"
      "meta"
      "env"
    ];

    isAutotools = buildSystem == "autotools";
    isCmake = buildSystem == "cmake";

    allTargetDeps = collectTargetDeps targetDeps;

    sharedCacheDeps = map (dep: {
      outPath = "${dep}";
      prefix = dep.passthru.prefix or spec.defaultPrefix;
      sharedCacheLibs = dep.passthru.sharedCacheLibs or [ ];
    }) (builtins.filter (dep: dep.passthru.isPresentInSharedCache or false) allTargetDeps);

    effectiveSdkRoot = sdk.mkSdk {
      name = "${raw.pname}-ios6-sdk";
      inherit sharedCacheDeps;
    };

    depPrefixes = map (dep: "${dep}${dep.passthru.prefix or spec.defaultPrefix}") allTargetDeps;

    cmakeToolchain = toolchain.mkCmakeToolchain {
      name = "${raw.pname}-ios6";
      sdkPath = effectiveSdkRoot;
      extraRootPaths = depPrefixes;
      inherit useLibcxx;
    };

    setupDepEnv = ''
      if [ -z "''${_IOS6_DEP_ENV_SET:-}" ]; then
        _IOS6_DEP_ENV_SET=1
        for _p in ${lib.escapeShellArgs depPrefixes}; do
          if [ -d "$_p/include" ]; then
            CPPFLAGS="''${CPPFLAGS:+$CPPFLAGS }-I$_p/include"
          fi
          if [ -d "$_p/lib" ]; then
            LDFLAGS="''${LDFLAGS:+$LDFLAGS }-L$_p/lib"
          fi
          for _pcdir in "$_p/lib/pkgconfig" "$_p/share/pkgconfig"; do
            if [ -d "$_pcdir" ]; then
              PKG_CONFIG_LIBDIR="''${PKG_CONFIG_LIBDIR:+$PKG_CONFIG_LIBDIR:}$_pcdir"
            fi
          done
        done
        export CPPFLAGS LDFLAGS PKG_CONFIG_LIBDIR
      fi
    '';

    debVersion = if revision != null then "${raw.version}-${revision}" else raw.version;
    userControl = debian.control or { };
    runtimeDepNames = map (
      dep: dep.passthru.runtimeLibPackage or dep.passthru.debian.control.Package or dep.pname
    ) runtimeDeps;
    mergedDepends = lib.unique (normalizeDepends (userControl.Depends or [ ]) ++ runtimeDepNames);
    basePkgName = userControl.Package or raw.pname;
    libPkgName = if libPackageName != null then libPackageName else "${basePkgName}-lib";
    devPkgName = if devPackageName != null then devPackageName else "${basePkgName}-dev";
    baseDisplayName = userControl.Name or basePkgName;
    runtimeLibPackage = if splitLib then libPkgName else basePkgName;

    mainDepends = lib.unique (mergedDepends ++ lib.optional splitLib libPkgName);

    fullDescription =
      if userMeta ? longDescription && userMeta.longDescription != "" then
        "${userMeta.description or raw.pname}\n${lib.removeSuffix "\n" userMeta.longDescription}"
      else
        userMeta.description or raw.pname;

    finalControl = {
      Package = raw.pname;
      Version = debVersion;
      Description = fullDescription;
    }
    // lib.optionalAttrs (userMeta ? homepage) {
      Homepage = userMeta.homepage;
    }
    // userControl
    // lib.optionalAttrs (mainDepends != [ ]) {
      Depends = mainDepends;
    };

    libControl = {
      Package = libPkgName;
      Name = "${baseDisplayName} (runtime library)";
      Version = debVersion;
      Section = userControl.Section or "Libraries";
      Priority = if libPriority != null then libPriority else userControl.Priority or "optional";
      Description = "Shared runtime library for ${baseDisplayName}\nContains the shared runtime libraries for ${baseDisplayName}.";
    }
    // lib.optionalAttrs (userMeta ? homepage) {
      Homepage = userMeta.homepage;
    }
    // lib.optionalAttrs (mergedDepends != [ ]) {
      Depends = mergedDepends;
    }
    // lib.optionalAttrs (libProvides != [ ]) {
      Provides = libProvides;
    }
    // lib.optionalAttrs (libReplaces != [ ]) {
      Replaces = libReplaces;
    };

    devControl = {
      Package = devPkgName;
      Name = "${baseDisplayName} (development files)";
      Version = debVersion;
      Section = "Development";
      Priority = "optional";
      Description = "Development files for ${baseDisplayName}\nContains headers, static libraries, and development files for building\nsoftware against ${baseDisplayName}.";
      Depends = [ runtimeLibPackage ];
    }
    // lib.optionalAttrs (userMeta ? homepage) {
      Homepage = userMeta.homepage;
    };

    mkSplitRoot =
      mode:
      pkgs.runCommand "${basePkgName}-${mode}-root" { nativeBuildInputs = [ pkgs.python3 ]; } ''
        python3 ${./split-root.py} \
          "${finalAttrs.finalPackage}" \
          "$out" \
          "${mode}" \
          "${prefix}" \
          "${if splitLib then "1" else "0"}" \
          "${if splitDev then "1" else "0"}" \
          ${lib.escapeShellArg (lib.concatStringsSep ":" devPaths)} \
          ${lib.escapeShellArg (lib.concatStringsSep ":" libPaths)} \
          "${toolchain.llvmBinDir}/llvm-objdump"
      '';

    finalDebian = {
      control = finalControl;
      scripts = debian.scripts or { };
      conffiles = debian.conffiles or [ ];
      triggers = debian.triggers or "";
    };

    mainDeb = mkDeb {
      root = if (splitLib || splitDev) then mkSplitRoot "main" else finalAttrs.finalPackage;
      inherit (finalDebian)
        control
        scripts
        conffiles
        triggers
        ;
    };

    libDeb =
      if splitLib then
        mkDeb {
          root = mkSplitRoot "lib";
          control = libControl;
        }
      else
        null;

    devDeb =
      if splitDev then
        mkDeb {
          root = mkSplitRoot "dev";
          control = devControl;
        }
      else
        null;

    allDebs = [ mainDeb ] ++ lib.optional splitLib libDeb ++ lib.optional splitDev devDeb;

    cmakeBuildAttrs = lib.optionalAttrs isCmake {
      dontUseCmakeConfigure = true;
      dontUseNinjaBuild = true;
      dontUseNinjaInstall = true;

      configurePhase =
        raw.configurePhase or ''
          runHook preConfigure
          cmake -G Ninja -B build \
            -DCMAKE_TOOLCHAIN_FILE="$IOS_CMAKE_TOOLCHAIN" \
            -DCMAKE_BUILD_TYPE=Release \
            -DCMAKE_INSTALL_PREFIX="${prefix}" \
            ${lib.escapeShellArgs cmakeFlags}
          runHook postConfigure
        '';

      buildPhase =
        raw.buildPhase or ''
          runHook preBuild
          ninja -C build -j"$NIX_BUILD_CORES"
          runHook postBuild
        '';

      installPhase =
        raw.installPhase or ''
          runHook preInstall
          DESTDIR="$out" ninja -C build install
          runHook postInstall
        '';
    };
  in
  cleanArgs
  // cmakeBuildAttrs
  // {
    dontFixup = false;
    dontAddPrefix = raw.dontAddPrefix or isAutotools;
    dontDisableStatic = raw.dontDisableStatic or isLibrary;

    configureFlags =
      lib.optionals isAutotools [
        "--host=${spec.cctoolsTarget}"
        "--prefix=${prefix}"
      ]
      ++ lib.optionals (isAutotools && isPresentInSharedCache) [
        "--enable-static"
        "--disable-shared"
      ]
      ++ (raw.configureFlags or [ ]);

    installFlags = lib.optional isAutotools "DESTDIR=$(out)" ++ (raw.installFlags or [ ]);

    nativeBuildInputs =
      (if useLibcxx then toolchain.crossToolsCxx else toolchain.crossToolsC)
      ++ lib.optionals isCmake [
        pkgs.cmake
        pkgs.ninja
      ]
      ++ extraNativeBuildInputs;

    preConfigure = setupDepEnv + (raw.preConfigure or "");
    preBuild = setupDepEnv + (raw.preBuild or "");

    env =
      userEnv
      // {
        CC = toolchain.crossCC;
        CPP = "${toolchain.crossCC} -E";
        AR = "${toolchain.llvmBinDir}/llvm-ar";
        RANLIB = "${toolchain.llvmBinDir}/llvm-ranlib";
        NM = "${toolchain.llvmBinDir}/llvm-nm";
        STRIP = "${toolchain.llvmBinDir}/llvm-strip";
        LIPO = "${toolchain.llvmBinDir}/llvm-lipo";
        INSTALL_NAME_TOOL = "${toolchain.llvmBinDir}/llvm-install-name-tool";
        LD = toolchain.ld;
        AS = "${toolchain.ios-bintools}/bin/${spec.cctoolsTarget}-as";

        IOS_HOST_TRIPLE = spec.iosHostTriple;
        IOS_ARCH = spec.iosArch;
        IOS_MIN_VERSION = spec.iosMinVersion;
        IOS_SDK_PATH = "${effectiveSdkRoot}";
        IOS_CMAKE_TOOLCHAIN = "${cmakeToolchain}";
        PREFIX = prefix;

        CPPFLAGS = mergeFlags (userEnv.CPPFLAGS or "") cppflags;
        CFLAGS = mergeFlags (userEnv.CFLAGS or "") cflags;
        CXXFLAGS = mergeFlags (userEnv.CXXFLAGS or "") cxxflags;
        LDFLAGS = mergeFlags (userEnv.LDFLAGS or "") ldflags;

        PKG_CONFIG_LIBDIR = "";
      }
      // lib.optionalAttrs useLibcxx {
        CXX = toolchain.crossCXX;
      }
      // lib.optionalAttrs isPresentInSharedCache {
        IOS_STATIC_ONLY = "1";
      };

    fixupPhase = ''
      runHook preFixup
      if [ -d "$out${prefix}/lib" ]; then
        find "$out${prefix}/lib" -maxdepth 2 -type f -name '*.la' -print -delete
      fi
      ${lib.optionalString isPresentInSharedCache ''
        if [ ! -d "$out${prefix}/lib" ]; then
          echo "ERROR: isPresentInSharedCache = true, but $out${prefix}/lib does not exist" >&2
          exit 1
        fi

        while IFS= read -r -d "" f; do
          echo "isPresentInSharedCache: removing $f"
          rm -f "$f"
        done < <(find "$out${prefix}/lib" -maxdepth 2 \( -type f -o -type l \) -name '*.dylib' -print0)

        if ! find "$out${prefix}/lib" -maxdepth 2 \( -type f -o -type l \) -name '*.a' | grep -q .; then
          echo "ERROR: isPresentInSharedCache = true, but no static library (*.a) was installed under $out${prefix}/lib" >&2
          exit 1
        fi
      ''}
      ${lib.optionalString signMachO ''
        python3 ${toolchain.signMachO} "${lib.getExe pkgs.ldid}" "$out" ${
          if stripMachO then ''"${toolchain.ios-bintools}/bin/${spec.cctoolsTarget}-strip"'' else ''""''
        }
      ''}
      runHook postFixup
    '';

    passthru = userPassthru // {
      inherit
        prefix
        isPresentInSharedCache
        sharedCacheLibs
        runtimeLibPackage
        libDeb
        devDeb
        ;
      targetDeps = allTargetDeps;
      effectiveSdkRoot = "${effectiveSdkRoot}";
      cmakeToolchain = "${cmakeToolchain}";
      debian = finalDebian;
      deb = mainDeb;
      debs = allDebs;
    };

    meta = {
      platforms = lib.platforms.linux;
    }
    // userMeta;
  }
)
