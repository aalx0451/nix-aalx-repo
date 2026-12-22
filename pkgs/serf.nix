{
  sources,
  mkPackage,
  hostPkgs,
  apr,
  apr-util,
  expat,
  libressl,
  zlib,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.serf) pname version src;
  revision = "3";
  devPackageName = "libserf-dev";
  isLibrary = true;

  postPatch = ''
    substituteInPlace SConstruct \
      --replace-fail \
        "env = Environment(" \
        "import os; env = Environment(ENV=os.environ, AR=os.environ['AR'], RANLIB=os.environ['RANLIB'], PLATFORM='darwin', LIBPATH=['${zlib}${spec.defaultPrefix}/lib', '${apr-util}${spec.defaultPrefix}/lib'], SHLIBPREFIX='lib', SHLIBSUFFIX='.dylib', SHLINKFLAGS=['-dynamiclib']," \
      --replace-fail "sys.platform == 'darwin'" "True" \
      --replace-warn "'-Wl,-soname=%s' % (LIBNAME,)" "'-Wl,-install_name,${spec.defaultPrefix}/lib/%s.dylib' % (LIBNAME,)"
    substituteInPlace buckets/ssl_buckets.c \
      --replace-fail 'OPENSSL_malloc_init();' '/* no-op with LibreSSL */'
    substituteInPlace SConstruct \
      --replace-fail 'def my_validator(key, val, env):' $'def my_validator(key, val, env):\n    return' \
      --replace-fail 'install_name_tool -id' "$INSTALL_NAME_TOOL -id"
  '';

  nativeBuildInputs = [ hostPkgs.scons ];
  targetDeps = [
    apr
    apr-util
    libressl
    zlib
  ];
  runtimeDeps = [
    apr
    apr-util
    expat
    libressl
  ];

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild
    scons -j"$NIX_BUILD_CORES" \
      PREFIX=${spec.defaultPrefix} \
      APR=${apr}${spec.defaultPrefix} \
      APU=${apr-util}${spec.defaultPrefix} \
      OPENSSL=${libressl}${spec.defaultPrefix} \
      ZLIB=${zlib}${spec.defaultPrefix} \
      CC="$CC" \
      CFLAGS="$CFLAGS $CPPFLAGS -I${apr}${spec.defaultPrefix}/include/apr-1 -I${apr-util}${spec.defaultPrefix}/include/apr-1" \
      LINKFLAGS="$LDFLAGS -L${apr-util}${spec.defaultPrefix}/lib"
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    scons install --install-sandbox="$out"
    runHook postInstall
  '';

  debian.control = {
    Name = "Apache Serf";
    Priority = "optional";
    Section = "Development";
    Package = "libserf-1-1";
    Provides = [
      "libserf"
      "serf"
    ];
    Replaces = [
      "libserf"
      "serf"
    ];
  };

  meta = {
    description = "High-performance asynchronous HTTP client library";
    longDescription = ''
      High-performance C HTTP client library built on APR and LibreSSL, used as
      the HTTP/HTTPS transport backend for Subversion.
    '';
    homepage = "https://serf.apache.org/";
  };
})
