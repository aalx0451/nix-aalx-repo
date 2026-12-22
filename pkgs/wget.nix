{
  sources,
  mkPackage,
  hostPkgs,
  gettext,
  libiconv,
  libunistring,
  pcre2,
  nettle,
  gnutls,
  zlib,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.wget) pname version src;
  revision = "2";
  buildSystem = "autotools";

  nativeBuildInputs = [ hostPkgs.pkg-config ];

  postPatch = ''
    substituteInPlace src/http-ntlm.c \
      --replace-fail 'nettle_md4_digest(&MD4, MD4_DIGEST_SIZE, ntbuffer);' 'nettle_md4_digest(&MD4, ntbuffer);'
  '';

  targetDeps = [
    gettext
    libiconv
    pcre2
    nettle
    gnutls
    zlib
  ];
  runtimeDeps = [
    libunistring
    pcre2
    nettle
    gnutls
  ];

  configureFlags = [
    "--with-ssl=gnutls"
    "--with-libiconv-prefix=${libiconv}${spec.defaultPrefix}"
    "--with-libintl-prefix=${gettext}${spec.defaultPrefix}"
    "--with-libgnutls-prefix=${gnutls}${spec.defaultPrefix}"
    "--without-libpsl"
  ];

  debian.control = {
    Name = "GNU Wget";
    Priority = "important";
    Section = "Networking";
  };

  meta = {
    description = "Non-interactive network file downloader";
    longDescription = ''
      Command-line tool for downloading files over HTTP, HTTPS (via GnuTLS), and
      FTP with recursive retrieval and resume support.
    '';
    homepage = "https://www.gnu.org/software/wget/";
  };
})
