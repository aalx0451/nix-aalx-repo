{
  sources,
  mkPackage,
  hostPkgs,
  readline,
  ncurses,
}:

mkPackage (finalAttrs: {
  inherit (sources.bc) pname version src;
  revision = "1";
  buildSystem = "autotools";

  nativeBuildInputs = [
    hostPkgs.bison
    hostPkgs.flex
    hostPkgs.texinfo
  ];

  targetDeps = [
    readline
    ncurses
  ];
  runtimeDeps = [
    readline
    ncurses
  ];

  configureFlags = [
    "--with-readline"
  ];

  debian.control = {
    Name = "GNU bc";
    Priority = "standard";
    Section = "Utilities";
  };

  meta = {
    description = "GNU arbitrary-precision calculator language";
    longDescription = ''
      Interactive arbitrary-precision numeric processing language (bc) and
      reverse-polish desktop calculator (dc) with Readline editing support.
    '';
    homepage = "https://www.gnu.org/software/bc/";
  };
})
