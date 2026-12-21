{
  lib,
  sources,
  mkPackage,
  ca-certificates,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.libressl) pname version src;
  revision = "3";
  buildSystem = "autotools";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libssl60";
  libProvides = [ "libressl-lib" ];
  libReplaces = [ "libressl-lib" ];
  libPaths = [ "${lib.removePrefix "/" spec.defaultPrefix}/etc/ssl" ];

  runtimeDeps = [ ca-certificates ];

  postPatch = ''
    substituteInPlace apps/openssl/apps_posix.c \
      --replace-fail \
        'clock_gettime(CLOCK_MONOTONIC, &now);' \
        '{ struct timeval tv; gettimeofday(&tv, NULL); now.tv_sec = tv.tv_sec; now.tv_nsec = tv.tv_usec * 1000L; }'
    substituteInPlace apps/Makefile.in \
      --replace-fail "SUBDIRS = ocspcheck openssl nc" "SUBDIRS = ocspcheck openssl"
  '';

  configureFlags = [
    "--disable-asm"
    "--disable-tests"
    "--disable-nc"
  ];

  postInstall = ''
    rm -f "$out${spec.defaultPrefix}/etc/ssl/cert.pem"
    ln -s /etc/ssl/certs/ca-certificates.crt "$out${spec.defaultPrefix}/etc/ssl/cert.pem"
  '';

  debian.control = {
    Name = "LibreSSL";
    Priority = "standard";
    Section = "Security";
    Provides = [ "openssl" ];
  };

  meta = {
    description = "Open-source TLS and cryptographic tools (openssl, ocspcheck)";
    longDescription = ''
      Command-line utilities from LibreSSL, the OpenBSD fork of OpenSSL. The
      shared runtime libraries live in libssl60.
    '';
    homepage = "https://www.libressl.org/";
  };
})
