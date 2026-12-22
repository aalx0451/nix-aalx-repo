{
  sources,
  mkPackage,
  hostPkgs,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.chicken) pname version src;
  revision = "2";
  buildSystem = "generic";
  dontConfigure = true;
  isLibrary = true;
  splitLib = true;
  libPackageName = "libchicken";
  libProvides = [ "chicken-lib" ];
  libReplaces = [ "chicken-lib" ];

  postPatch = ''
    substituteInPlace runtime.c \
      --replace-fail $'struct timespec tm;\n\tclock_gettime(CLOCK_MONOTONIC, &tm);\n\treturn tm.tv_nsec / 1000 + tm.tv_sec * 1000000;' $'struct timeval tv;\n\tgettimeofday(&tv, NULL);\n\treturn tv.tv_usec + tv.tv_sec * 1000000;'
  '';

  buildPhase = ''
    runHook preBuild
    make -j"$NIX_BUILD_CORES" \
      PLATFORM=macosx \
      ARCH=unused \
      PREFIX=${spec.defaultPrefix} \
      C_COMPILER="$CC" \
      LIBRARIAN="$AR" \
      POSTINSTALL_PROGRAM="$INSTALL_NAME_TOOL" \
      C_COMPILER_OPTIMIZATION_OPTIONS="$CFLAGS" \
      LINKER_OPTIONS="$LDFLAGS"
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    make install \
      PLATFORM=macosx \
      ARCH=unused \
      PREFIX=${spec.defaultPrefix} \
      DESTDIR="$out" \
      C_COMPILER="$CC" \
      LIBRARIAN="$AR" \
      POSTINSTALL_PROGRAM="$INSTALL_NAME_TOOL"
    runHook postInstall
  '';

  debian.control = {
    Name = "CHICKEN Scheme";
    Section = "Development";
  };

  meta = {
    description = "Scheme compiler targeting C";
    longDescription = ''
      R5RS/R7RS Scheme compiler and interpreter that translates Scheme code into
      portable C, including the csi REPL and csc compiler driver.
    '';
    homepage = "https://call-cc.org/";
  };
})
