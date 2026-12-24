{
  sources,
  mkPackage,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.xxhash) pname version src;
  revision = "2";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libxxhash0";
  libPriority = "important";
  libProvides = [ "xxhash-lib" ];
  libReplaces = [ "xxhash-lib" ];

  dontConfigure = true;

  makeFlags = [
    "PREFIX=${spec.defaultPrefix}"
    "UNAME=Darwin"
  ];

  installFlags = [
    "PREFIX=${spec.defaultPrefix}"
    "UNAME=Darwin"
    "DESTDIR=$(out)"
  ];

  debian.control = {
    Name = "xxHash";
    Section = "Development";
  };

  meta = {
    description = "Extremely fast non-cryptographic hash utility";
    longDescription = ''
      Provides the xxhsum command-line checksum tool for XXH32, XXH64, and XXH3.
      The shared library lives in libxxhash0.
    '';
    homepage = "https://xxhash.com/";
  };
})
