{
  sources,
  mkPackage,
  hostPkgs,
  curl,
  libressl,
  expat,
  zlib,
  gettext,
  libiconv,
  pcre2,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.git) pname version src;
  revision = "1";
  buildSystem = "autotools";

  nativeBuildInputs = [
    hostPkgs.pkg-config
    hostPkgs.perl
    hostPkgs.gettext
  ];

  targetDeps = [
    curl
    libressl
    expat
    zlib
    gettext
    libiconv
    pcre2
  ];
  runtimeDeps = [
    curl
    libressl
    expat
    pcre2
  ];

  ldflags = [ "-Wl,-framework,CoreFoundation" ];

  configureFlags = [
    "--with-curl=${curl}${spec.defaultPrefix}"
    "--with-openssl=${libressl}${spec.defaultPrefix}"
    "--with-expat=${expat}${spec.defaultPrefix}"
    "--with-zlib=${zlib}${spec.defaultPrefix}"
    "--with-libpcre2=${pcre2}${spec.defaultPrefix}"
    "--with-iconv=${libiconv}${spec.defaultPrefix}"
    "--without-tcltk"
    "--without-python"
    "ac_cv_fread_reads_directories=yes"
    "ac_cv_snprintf_returns_bogus=no"
    "ac_cv_lib_curl_curl_global_init=yes"
    "ac_cv_iconv_omits_bom=no"
  ];

  makeFlags = [
    "uname_S=Darwin"
    "uname_R=11.0.0"
    "uname_P=arm"
    "NO_TCLTK=1"
    "NO_PERL=1"
    "NO_PYTHON=1"
    "USE_LIBPCRE2=1"
    "INSTALL_SYMLINKS=1"
    "FSMONITOR_DAEMON_BACKEND="
    "FSMONITOR_OS_SETTINGS="
    "NO_RUST=1"
    "CURL_CONFIG=true"
    "CURL_LIBCURL=-lcurl"
  ];

  installFlags = [
    "uname_S=Darwin"
    "uname_R=11.0.0"
    "uname_P=arm"
    "NO_TCLTK=1"
    "NO_PERL=1"
    "NO_PYTHON=1"
    "USE_LIBPCRE2=1"
    "INSTALL_SYMLINKS=1"
    "FSMONITOR_DAEMON_BACKEND="
    "FSMONITOR_OS_SETTINGS="
    "NO_RUST=1"
    "CURL_CONFIG=true"
    "CURL_LIBCURL=-lcurl"
    "DESTDIR=$(out)"
  ];

  debian.control = {
    Name = "Git";
    Section = "Development";
  };

  meta = {
    description = "Distributed version control system";
    longDescription = ''
      Fast, scalable distributed version control system with HTTPS support via
      libcurl and LibreSSL.
    '';
    homepage = "https://git-scm.com/";
  };
})
