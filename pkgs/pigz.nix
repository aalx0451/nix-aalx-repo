{
  sources,
  mkPackage,
  zlib,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.pigz) pname version src;
  revision = "1";

  targetDeps = [ zlib ];

  cflags = [
    "-Wall"
    "-Wextra"
    "-Wno-unknown-pragmas"
  ];

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild
    make -j"$NIX_BUILD_CORES" \
      CC="$CC" \
      CFLAGS="$CFLAGS $CPPFLAGS" \
      LDFLAGS="$LDFLAGS" \
      pigz
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 pigz "$out${spec.defaultPrefix}/bin/pigz"
    ln -s pigz "$out${spec.defaultPrefix}/bin/unpigz"
    install -Dm644 pigz.1 "$out${spec.defaultPrefix}/share/man/man1/pigz.1"
    runHook postInstall
  '';

  debian.control = {
    Name = "pigz";
    Priority = "required";
    Section = "Utilities";
  };

  meta = {
    description = "Parallel implementation of gzip";
    longDescription = ''
      Multi-threaded implementation of gzip that uses multiple CPU cores when
      compressing data into standard .gz archives.
    '';
    homepage = "https://zlib.net/pigz/";
  };
})
