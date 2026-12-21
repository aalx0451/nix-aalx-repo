{
  sources,
  mkPackage,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.zlib) pname version src;
  revision = "2";
  devPackageName = "zlib1g-dev";
  isPresentInSharedCache = true;
  splitDev = false;

  env.CHOST = spec.iosHostTriple;

  dontAddPrefix = true;
  dontAddDisableDepTrack = true;
  dontDisableStatic = true;
  configureFlags = [
    "--static"
    "--prefix=${spec.defaultPrefix}"
  ];
  installFlags = [ "DESTDIR=$(out)" ];

  debian.control = {
    Name = "zlib";
    Section = "Development";
    Author = "Jean-loup Gailly and Mark Adler";
    Package = "zlib1g";
    Provides = [
      "libzlib"
      "zlib"
    ];
    Replaces = [
      "libzlib"
      "zlib"
    ];
  };

  meta = {
    description = "General-purpose lossless data compression library";
    longDescription = ''
      Widely used DEFLATE lossless data compression library.
    '';
    homepage = "https://zlib.net/";
  };
})
