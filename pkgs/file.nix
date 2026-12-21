{
  sources,
  mkPackage,
  hostPkgs,
  zlib,
  bzip2,
  xz,
}:

let
  inherit (sources.file) pname version src;

  # file requires a matching host binary to compile magic.mgc when cross-compiling.
  hostFile = hostPkgs.stdenv.mkDerivation {
    pname = "file-host";
    inherit version src;
    configureFlags = [
      "--disable-bzlib"
      "--disable-xzlib"
      "--disable-zlib"
    ];
  };
in
mkPackage {
  inherit pname version src;
  revision = "2";
  buildSystem = "autotools";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libmagic1";
  libProvides = [ "file-lib" ];
  libReplaces = [ "file-lib" ];

  nativeBuildInputs = [ hostFile ];
  targetDeps = [
    zlib
    bzip2
    xz
  ];

  debian.control = {
    Name = "file";
    Priority = "important";
    Section = "Utilities";
  };

  meta = {
    description = "Utility for identifying file types by content";
    longDescription = ''
      Determines file formats using magic tests and language heuristics rather
      than filename extensions. The libmagic shared library lives in libmagic1.
    '';
    homepage = "https://www.darwinsys.com/file/";
  };
}
