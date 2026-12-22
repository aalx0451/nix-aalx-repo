{
  lib,
  sources,
  mkPackage,
  hostPkgs,
  gettext,
  libressl,
  readline,
  zlib,
  ncurses,
  bzip2,
  spec,
}:

let
  inherit (sources.python) pname version src;

  hostPython27 = hostPkgs.stdenv.mkDerivation {
    pname = "python2-host";
    inherit version src;
    env.NIX_CFLAGS_COMPILE = "-std=gnu89 -Wno-error";
    configureFlags = [
      "--disable-ipv6"
      "--without-ensurepip"
    ];
  };
in
mkPackage {
  inherit pname version src;
  revision = "4";
  buildSystem = "autotools";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libpython2.7";
  libProvides = [ "python2-lib" ];
  libReplaces = [ "python2-lib" ];
  devPaths = [ "${lib.removePrefix "/" spec.defaultPrefix}/lib/python2.7/config/libpython*.a" ];

  postPatch = ''
    substituteInPlace configure \
      --replace-fail 'as_fn_error $? "cross build not supported for $host" "$LINENO" 5' 'MACHDEP="darwin"' \
      --replace-fail "Unexpected output of 'arch' on OSX" "Unexpected" \
      --replace-fail 'case `/usr/bin/arch` in' 'case i386 in'
  '';

  nativeBuildInputs = [
    hostPython27
    hostPkgs.pkg-config
  ];
  targetDeps = [
    gettext
    libressl
    readline
    zlib
    ncurses
    bzip2
  ];
  runtimeDeps = [
    libressl
    readline
    ncurses
  ];

  configureFlags = [
    "--build=x86_64-pc-linux-gnu"
    "--enable-shared"
    "--enable-ipv6"
    "--disable-toolbox-glue"
    "PYTHON_FOR_BUILD=${hostPython27}/bin/python2.7"
    "MACHDEP=darwin"
    "ac_sys_system=Darwin"
    "ac_sys_release=11"
    "ac_cv_file__dev_ptmx=yes"
    "ac_cv_file__dev_ptc=no"
    "ac_cv_have_long_long_format=yes"
  ];

  postInstall = ''
    chmod -R u+w "$out"
    rm -f "$out${spec.defaultPrefix}/bin/idle" "$out${spec.defaultPrefix}/bin/pydoc"
    rm -rf "$out${spec.defaultPrefix}/lib/python2.7/test" \
           "$out${spec.defaultPrefix}/lib/python2.7/idlelib" \
           "$out${spec.defaultPrefix}/lib/python2.7/lib-tk"
  '';

  debian.control = {
    Package = "python2";
    Name = "Python 2";
    Priority = "optional";
    Section = "Development";
    Provides = [ "python" ];
    Replaces = [ "python" ];
  };

  meta = {
    description = "Legacy Python 2.7 interpreter";
    longDescription = ''
      End-of-life Python 2.7 runtime retained for compatibility with older scripts
      and tools. Runtime shared library lives in libpython2.7.
    '';
    homepage = "https://www.python.org/";
  };
}
