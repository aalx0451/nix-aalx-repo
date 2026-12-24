{
  sources,
  mkPackage,
}:

mkPackage (finalAttrs: {
  inherit (sources.xz) pname version src;
  revision = "1";
  buildSystem = "autotools";
  isPresentInSharedCache = true;

  dontDisableStatic = true;
  configureFlags = [
    "--enable-static"
    "--disable-shared"
    "--disable-nls"
    "--disable-doc"
  ];

  debian.control = {
    Name = "XZ Utils";
    Priority = "standard";
    Section = "Archiving";
    Provides = [
      "lzma"
      "liblzma"
    ];
  };

  meta = {
    description = "XZ/LZMA compression utilities";
    longDescription = ''
      Lossless compression utilities (xz, unxz, xzcat, lzma) offering high
      compression ratios.
    '';
    homepage = "https://tukaani.org/xz/";
  };
})
