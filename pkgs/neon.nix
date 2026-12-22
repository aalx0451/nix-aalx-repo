{
  sources,
  mkPackage,
  hostPkgs,
  expat,
  libressl,
  zlib,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.neon) pname version src;
  revision = "1";
  buildSystem = "autotools";
  isLibrary = true;

  nativeBuildInputs = [ hostPkgs.pkg-config ];

  postPatch = ''
    substituteInPlace src/ne_openssl.c \
      --replace-fail '#if OPENSSL_VERSION_NUMBER >= 0x10101000' '#if OPENSSL_VERSION_NUMBER >= 0x10101000 && !defined(LIBRESSL_VERSION_NUMBER)'
  '';

  targetDeps = [
    expat
    libressl
    zlib
  ];
  runtimeDeps = [
    expat
    libressl
  ];

  configureFlags = [
    "--with-ssl=openssl"
    "--with-libs=${libressl}${spec.defaultPrefix}"
    "--with-expat"
    "--disable-nls"
    "--disable-webdav-tests"
  ];

  debian.control = {
    Package = "libneon";
    Name = "neon";
    Section = "Development";
    Provides = [ "neon" ];
    Replaces = [ "neon" ];
  };

  meta = {
    description = "HTTP and WebDAV client library";
    longDescription = ''
      HTTP/1.1 and WebDAV client library with C interfaces for XML parsing and
      TLS via LibreSSL.
    '';
    homepage = "https://notroj.github.io/neon/";
  };
})
