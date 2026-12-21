{
  sources,
  mkPackage,
  hostPkgs,
  nettle,
  gmp,
  libtasn1,
  gettext,
  libiconv,
  libunistring,
  zlib,
  zstd,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.gnutls) pname version src;
  revision = "4";
  buildSystem = "autotools";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libgnutls30";
  libProvides = [ "gnutls-lib" ];
  libReplaces = [ "gnutls-lib" ];

  nativeBuildInputs = [ hostPkgs.pkg-config ];

  targetDeps = [
    nettle
    gmp
    libtasn1
    gettext
    libiconv
    libunistring
    zlib
    zstd
  ];
  runtimeDeps = [
    gmp
    libtasn1
    libunistring
    nettle
    zstd
  ];

  ldflags = [
    "-Wl,-framework,CoreFoundation"
  ];

  configureFlags = [
    "--without-p11-kit"
    "--without-idn"
    "--without-brotli"
    "--with-zstd"
    "--without-tpm"
    "--without-tpm2"
    "--disable-hardware-acceleration"
    "--disable-doc"
    "--disable-tests"
    "--with-libiconv-prefix=${libiconv}${spec.defaultPrefix}"
    "--with-libintl-prefix=${gettext}${spec.defaultPrefix}"
  ];

  debian.control = {
    Name = "GnuTLS";
    Priority = "optional";
    Section = "Security";
  };

  meta = {
    description = "Transport Layer Security (TLS) command-line tools";
    longDescription = ''
      Command-line utilities such as gnutls-cli, certtool, and psktool for TLS
      and X.509 certificate inspection. The shared library lives in libgnutls30.
    '';
    homepage = "https://www.gnutls.org/";
  };
})
