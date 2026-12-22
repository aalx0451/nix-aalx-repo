{
  sources,
  mkPackage,
  hostPkgs,
  zlib,
}:

mkPackage (finalAttrs: {
  inherit (sources.nghttp2) pname version src;
  revision = "2";
  devPackageName = "libnghttp2-dev";
  buildSystem = "autotools";
  isLibrary = true;

  nativeBuildInputs = [ hostPkgs.pkg-config ];
  targetDeps = [ zlib ];

  configureFlags = [ "--enable-lib-only" ];

  debian.control = {
    Name = "nghttp2";
    Section = "Development";
    Package = "libnghttp2-14";
    Provides = [
      "libnghttp2"
      "nghttp2"
    ];
    Replaces = [
      "libnghttp2"
      "nghttp2"
    ];
  };

  meta = {
    description = "HTTP/2 C library";
    longDescription = ''
      Implementation of the HTTP/2 framing layer in C, providing the shared
      libnghttp2 library used by curl.
    '';
    homepage = "https://nghttp2.org/";
  };
})
