{
  sources,
  mkPackage,
  ncurses,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.readline) pname version src;
  revision = "3";
  devPackageName = "libreadline-dev";
  buildSystem = "autotools";
  isLibrary = true;

  targetDeps = [ ncurses ];

  configureFlags = [
    "--with-curses"
    "bash_cv_wcwidth_broken=no"
  ];

  postInstall = ''
    rm -rf "$out${spec.defaultPrefix}/share/doc" "$out${spec.defaultPrefix}/share/info"
  '';

  debian.control = {
    Name = "GNU Readline";
    Priority = "important";
    Section = "Development";
    Package = "libreadline8";
    Provides = [ "libreadline" ];
    Replaces = [ "libreadline" ];
  };

  meta = {
    description = "Library for interactive line editing and history";
    longDescription = ''
      GNU Readline and History libraries providing Emacs and vi line editing
      and command history for interactive programs.
    '';
    homepage = "https://tiswww.case.edu/php/chet/readline/rltop.html";
  };
})
