{
  sources,
  mkPackage,
  hostPkgs,
  libressl,
  libssh2,
  nghttp2,
  zlib,
  zstd,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.curl) pname version src;
  revision = "4";
  buildSystem = "autotools";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libcurl4";
  libProvides = [ "curl-lib" ];
  libReplaces = [ "curl-lib" ];

  nativeBuildInputs = [ hostPkgs.pkg-config ];

  targetDeps = [
    libressl
    libssh2
    nghttp2
    zlib
    zstd
  ];
  runtimeDeps = [
    libressl
    libssh2
    nghttp2
    zstd
  ];

  configureFlags = [
    "--with-openssl=${libressl}${spec.defaultPrefix}"
    "--with-ca-bundle=/etc/ssl/certs/ca-certificates.crt"
    "--with-ca-path=/etc/ssl/certs"
    "--without-gnutls"
    "--with-libssh2=${libssh2}${spec.defaultPrefix}"
    "--with-nghttp2=${nghttp2}${spec.defaultPrefix}"
    "--with-zlib=${zlib}${spec.defaultPrefix}"
    "--without-libpsl"
    "--without-libidn2"
    "--without-brotli"
    "--with-zstd=${zstd}${spec.defaultPrefix}"
    "--disable-ldap"
    "--disable-ldaps"
    "--disable-manual"
  ];

  debian.control = {
    Name = "cURL";
    Section = "Networking";
  };

  meta = {
    description = "Command-line tool for transferring data with URLs";
    longDescription = ''
      Supports HTTP/HTTPS (with HTTP/2 via nghttp2), FTP, SFTP/SCP (via libssh2),
      and more using LibreSSL for TLS. The shared library lives in libcurl4.
    '';
    homepage = "https://curl.se/";
  };
})
