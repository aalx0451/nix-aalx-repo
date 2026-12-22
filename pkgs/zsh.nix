{
  sources,
  mkPackage,
  ncurses,
  readline,
  libiconv,
}:

mkPackage (finalAttrs: {
  inherit (sources.zsh) pname version src;
  revision = "2";
  buildSystem = "autotools";
  isLibrary = true;
  splitDev = false;

  targetDeps = [
    ncurses
    readline
    libiconv
  ];
  runtimeDeps = [
    ncurses
    readline
  ];

  configureFlags = [
    "--with-tcsetpgrp"
    "--enable-pcre=no"
    "--enable-cap=no"
    "zsh_cv_sys_dynamic_clash_ok=yes"
  ];

  debian.control = {
    Name = "Zsh";
    Section = "Terminal_Support";
  };

  meta = {
    description = "Interactive shell and powerful scripting language";
    longDescription = ''
      Extensible Unix shell with powerful completion, globbing, themes, and
      interactive line editing.
    '';
    homepage = "https://www.zsh.org/";
  };
})
