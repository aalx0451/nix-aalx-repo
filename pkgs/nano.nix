{
  sources,
  mkPackage,
  ncurses,
  zlib,
}:

mkPackage (finalAttrs: {
  inherit (sources.nano) pname version src;
  revision = "1";
  buildSystem = "autotools";

  targetDeps = [
    ncurses
    zlib
  ];
  runtimeDeps = [ ncurses ];

  configureFlags = [
    "--disable-nls"
    "--enable-utf8"
  ];

  debian.control = {
    Name = "GNU nano";
    Priority = "standard";
    Section = "Text_Editors";
  };

  meta = {
    description = "Simple and user-friendly terminal text editor";
    longDescription = ''
      Lightweight, approachable terminal text editor with syntax highlighting,
      search/replace, and interactive shortcut hints.
    '';
    homepage = "https://www.nano-editor.org/";
  };
})
