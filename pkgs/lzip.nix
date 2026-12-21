{
  sources,
  mkPackage,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.lzip) pname version src;
  revision = "1";
  useLibcxx = true;

  dontAddPrefix = true;
  dontAddDisableDepTrack = true;
  configurePhase = ''
    runHook preConfigure
    ./configure \
      --prefix="${spec.defaultPrefix}" \
      CXX="$CXX" \
      CXXFLAGS="$CXXFLAGS" \
      LDFLAGS="$LDFLAGS"
    runHook postConfigure
  '';

  installFlags = [ "DESTDIR=$(out)" ];

  debian.control = {
    Name = "Lzip";
    Section = "Archiving";
  };

  meta = {
    description = "Lossless LZMA-based data compressor";
    longDescription = ''
      Simple, lossless data compressor based on the LZMA algorithm with built-in
      integrity checking for long-term archiving.
    '';
    homepage = "https://www.nongnu.org/lzip/";
  };
})
