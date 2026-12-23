{
  sources,
  mkPackage,
  hostPkgs,
  slang,
  glib,
  ncurses,
  gettext,
  libiconv,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.mc) pname version src;
  revision = "1";
  buildSystem = "autotools";

  nativeBuildInputs = [
    hostPkgs.pkg-config
    hostPkgs.perl
  ];
  targetDeps = [
    slang
    glib
    ncurses
    gettext
    libiconv
  ];
  runtimeDeps = [
    slang
    glib
    ncurses
  ];

  cppflags = [
    "-I${glib}${spec.defaultPrefix}/include/glib-2.0"
    "-I${glib}${spec.defaultPrefix}/lib/glib-2.0/include"
  ];

  configureFlags = [
    "--with-screen=slang"
    "--disable-nls"
    "--without-x"
  ];

  debian.control = {
    Name = "Midnight Commander";
    Section = "Utilities";
  };

  meta = {
    description = "Visual text-mode file manager for Unix-like systems";
    longDescription = ''
      Dual-pane terminal file manager with built-in viewer, editor, archive
      browsing, and virtual filesystem support.
    '';
    homepage = "https://midnight-commander.org/";
  };
})
