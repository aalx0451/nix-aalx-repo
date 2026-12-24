{
  sources,
  mkPackage,
  ncurses,
}:

mkPackage (finalAttrs: {
  inherit (sources.libedit) pname src;
  version = "3.1";
  revision = "2";
  devPackageName = "libedit-dev";
  buildSystem = "autotools";
  isLibrary = true;

  targetDeps = [ ncurses ];

  configureFlags = [
    "--disable-examples"
  ];

  debian.control = {
    Name = "libedit";
    Priority = "standard";
    Section = "System";
    Package = "libedit0";
    Provides = [ "libedit" ];
    Replaces = [ "libedit" ];
  };

  meta = {
    description = "BSD-licensed command-line editing library";
    longDescription = ''
      NetBSD editline library providing generic line editing, history, and
      tokenization functions compatible with Readline applications.
    '';
    homepage = "https://thrysoee.dk/editline/";
  };
})
