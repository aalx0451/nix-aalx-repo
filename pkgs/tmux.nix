{
  sources,
  mkPackage,
  hostPkgs,
  libevent,
  ncurses,
}:

mkPackage (finalAttrs: {
  inherit (sources.tmux) pname version src;
  revision = "1";
  buildSystem = "autotools";

  nativeBuildInputs = [
    hostPkgs.pkg-config
    hostPkgs.bison
  ];

  targetDeps = [
    libevent
    ncurses
  ];
  runtimeDeps = [
    libevent
    ncurses
  ];

  configureFlags = [
    "--enable-utf8proc=no"
    "--disable-jemalloc"
  ];

  debian.control = {
    Name = "tmux";
    Priority = "standard";
    Section = "Terminal_Support";
  };

  meta = {
    description = "Terminal multiplexer";
    longDescription = ''
      Enables multiple persistent terminal sessions to be created, accessed,
      and controlled from a single SSH connection or terminal window.
    '';
    homepage = "https://github.com/tmux/tmux";
  };
})
