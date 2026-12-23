{
  sources,
  mkPackage,
  hostPkgs,
  ncurses,
}:

mkPackage (finalAttrs: {
  inherit (sources.ncdu) pname version src;
  revision = "1";
  buildSystem = "autotools";

  nativeBuildInputs = [ hostPkgs.pkg-config ];
  targetDeps = [ ncurses ];
  runtimeDeps = [ ncurses ];

  debian.control = {
    Name = "ncdu";
    Section = "System";
  };

  meta = {
    description = "NCurses-based disk usage analyzer";
    longDescription = ''
      Fast terminal disk usage analyzer with an interactive ncurses interface
      for inspecting and deleting large directories.
    '';
    homepage = "https://dev.yorhel.nl/ncdu";
  };
})
