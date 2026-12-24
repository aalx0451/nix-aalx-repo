{
  sources,
  mkPackage,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.bzip2) pname version src;
  revision = "1";
  isPresentInSharedCache = true;

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild
    make -j"$NIX_BUILD_CORES" \
      CC="$CC" \
      AR="$AR" \
      RANLIB="$RANLIB" \
      CFLAGS="$CFLAGS -Wall -Winline -D_FILE_OFFSET_BITS=64" \
      LDFLAGS="$LDFLAGS" \
      libbz2.a bzip2 bzip2recover
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    make install PREFIX="$out${spec.defaultPrefix}"
    if [ -d "$out${spec.defaultPrefix}/man" ]; then
      mkdir -p "$out${spec.defaultPrefix}/share"
      mv "$out${spec.defaultPrefix}/man" "$out${spec.defaultPrefix}/share/man"
    fi
    runHook postInstall
  '';

  debian.control = {
    Name = "bzip2";
    Priority = "standard";
    Section = "Development";
    Provides = "bzip2-dev";
  };

  meta = {
    description = "Block-sorting file compressor and decompression tools";
    longDescription = ''
      High-quality lossless compressor based on the Burrows-Wheeler transform.
      Includes bzip2, bunzip2, bzcat, and helper scripts for compressed archives.
    '';
    homepage = "https://sourceware.org/bzip2/";
  };
})
