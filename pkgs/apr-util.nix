{
  sources,
  mkPackage,
  apr,
  expat,
  sqlite3,
  libiconv,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.apr-util) pname version src;
  revision = "2";
  devPackageName = "libapr-util-dev";
  buildSystem = "autotools";
  isLibrary = true;

  targetDeps = [
    apr
    expat
    sqlite3
    libiconv
  ];
  runtimeDeps = [
    apr
    expat
  ];

  configureFlags = [
    "--with-apr=${apr}${spec.defaultPrefix}"
    "--with-expat=${expat}${spec.defaultPrefix}"
    "--with-sqlite3=${sqlite3}${spec.defaultPrefix}"
    "--with-iconv=${libiconv}${spec.defaultPrefix}"
    "--without-berkeley-db"
  ];

  postConfigure = ''
    substituteInPlace build/rules.mk \
      --replace-warn "${spec.defaultPrefix}/build-1" "${apr}${spec.defaultPrefix}/build-1"
  '';

  makeFlags = [
    "apr_builddir=${apr}${spec.defaultPrefix}/build-1"
    "apr_builders=${apr}${spec.defaultPrefix}/build-1"
  ];

  debian.control = {
    Name = "APR-util";
    Priority = "standard";
    Section = "Development";
    Package = "libaprutil1";
    Provides = [
      "libapr-util"
      "apr-util"
    ];
    Replaces = [
      "libapr-util"
      "apr-util"
    ];
  };

  meta = {
    description = "Utility and data structure library for Apache Portable Runtime";
    longDescription = ''
      Companion utility library for APR providing database, XML (Expat), crypto,
      URI, and data-structure abstractions used by Subversion and Serf.
    '';
    homepage = "https://apr.apache.org/";
  };
})
