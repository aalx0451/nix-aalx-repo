{
  sources,
  mkPackage,
  hostPkgs,
  apr,
  apr-util,
  expat,
  neon,
  serf,
  zlib,
  libressl,
  sqlite3,
  lz4,
  gettext,
  file,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.subversion) pname version src;
  revision = "2";
  buildSystem = "autotools";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libsvn1";
  libProvides = [ "subversion-lib" ];
  libReplaces = [ "subversion-lib" ];

  nativeBuildInputs = [
    hostPkgs.pkg-config
    hostPkgs.python3
  ];
  targetDeps = [
    apr
    apr-util
    expat
    serf
    zlib
    libressl
    sqlite3
    lz4
    gettext
  ];
  runtimeDeps = [
    apr
    apr-util
    expat
    serf
    libressl
    lz4
    file
  ];

  cppflags = [
    "-I${apr}${spec.defaultPrefix}/include/apr-1"
    "-I${apr-util}${spec.defaultPrefix}/include/apr-1"
    "-I${serf}${spec.defaultPrefix}/include/serf-1"
  ];

  configureFlags = [
    "--with-apr=${apr}${spec.defaultPrefix}"
    "--with-apr-util=${apr-util}${spec.defaultPrefix}"
    "--with-expat=${expat}${spec.defaultPrefix}/include:${expat}${spec.defaultPrefix}/lib:expat"
    "--with-serf=${serf}${spec.defaultPrefix}"
    "--with-zlib=${zlib}${spec.defaultPrefix}"
    "--with-sqlite=${sqlite3}${spec.defaultPrefix}"
    "--with-lz4=${lz4}${spec.defaultPrefix}"
    "--with-utf8proc=internal"
    "--disable-keychain"
    "--without-apxs"
    "--without-swig"
    "--without-berkeley-db"
  ];

  debian.control = {
    Name = "Apache Subversion";
    Priority = "standard";
    Section = "Data_Storage";
  };

  meta = {
    description = "Centralized version control system";
    longDescription = ''
      Centralized version control system (svn, svnadmin, svnlook, svnserve)
      with HTTPS repository access via Serf and LibreSSL.
    '';
    homepage = "https://subversion.apache.org/";
  };
})
