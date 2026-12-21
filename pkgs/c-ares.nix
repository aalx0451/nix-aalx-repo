{
  sources,
  mkPackage,
}:

mkPackage (finalAttrs: {
  inherit (sources.c-ares) pname version src;
  revision = "2";
  devPackageName = "libc-ares-dev";
  buildSystem = "autotools";
  isLibrary = true;

  debian.control = {
    Name = "c-ares";
    Section = "Libraries";
    Package = "libcares2";
    Provides = [
      "libc-ares"
      "c-ares"
    ];
    Replaces = [
      "libc-ares"
      "c-ares"
    ];
  };

  meta = {
    description = "C library for asynchronous DNS resolution";
    longDescription = ''
      Lightweight C library for performing DNS requests and hostname lookups
      asynchronously without blocking.
    '';
    homepage = "https://c-ares.org/";
  };
})
