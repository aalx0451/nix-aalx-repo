{
  sources,
  mkPackage,
  hostPkgs,
  m4,
}:

mkPackage (finalAttrs: {
  inherit (sources.libtool) pname version src;
  revision = "3";
  buildSystem = "autotools";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libltdl7";
  libProvides = [ "libtool-lib" ];
  libReplaces = [ "libtool-lib" ];

  nativeBuildInputs = [
    hostPkgs.m4
    hostPkgs.help2man
  ];
  runtimeDeps = [ m4 ];

  debian.control = {
    Name = "GNU Libtool";
    Section = "Development";
    Provides = "com.deltaman.libtool";
  };

  meta = {
    description = "Generic library support script and runtime loader";
    longDescription = ''
      GNU Libtool script (libtool, libtoolize) for building portable shared and
      static libraries. The libltdl runtime library lives in libltdl7.
    '';
    homepage = "https://www.gnu.org/software/libtool/";
  };
})
