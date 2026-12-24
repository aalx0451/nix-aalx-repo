{
  sources,
  mkPackage,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.lz4) pname version src;
  revision = "2";
  isLibrary = true;
  splitLib = true;
  libPackageName = "liblz4-1";
  libPriority = "important";
  libProvides = [ "lz4-lib" ];
  libReplaces = [ "lz4-lib" ];

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild
    make -j"$NIX_BUILD_CORES" \
      CC="$CC" \
      AR="$AR" \
      CFLAGS="$CFLAGS" \
      LDFLAGS="$LDFLAGS" \
      TARGET_OS=Darwin \
      lib lz4
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    make install \
      PREFIX="${spec.defaultPrefix}" \
      DESTDIR="$out" \
      TARGET_OS=Darwin
    runHook postInstall
  '';

  debian.control = {
    Name = "LZ4";
    Section = "Archiving";
  };

  meta = {
    description = "Fast lossless compression command-line tool";
    longDescription = ''
      Extremely fast lossless compression algorithm focused on compression and
      decompression speed. The shared library lives in liblz4-1.
    '';
    homepage = "https://github.com/lz4/lz4";
  };
})
