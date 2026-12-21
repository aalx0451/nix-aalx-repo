{
  sources,
  mkPackage,
  ncurses,
  libiconv,
}:

mkPackage (finalAttrs: {
  inherit (sources.slang) pname version src;
  revision = "2";
  buildSystem = "autotools";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libslang2";
  libProvides = [ "slang-lib" ];
  libReplaces = [ "slang-lib" ];

  postPatch = ''
    substituteInPlace src/Makefile.in \
      --replace-warn '/bin/ln' 'ln'
    substituteInPlace slsh/Makefile.in \
      --replace-warn '-ltermcap' '-lncurses'
    substituteInPlace configure \
      --replace-warn '-ltermcap' '-lncurses'
  '';

  targetDeps = [
    ncurses
    libiconv
  ];
  runtimeDeps = [ ncurses ];

  ldflags = [ "-lncurses" ];

  dontDisableStatic = true;
  enableParallelBuilding = false;

  debian.control = {
    Name = "S-Lang";
    Section = "Utilities";
  };

  meta = {
    description = "Multi-platform programmer's scripting language and tools";
    longDescription = ''
      Provides the slsh interpreter and slang runtime support for terminal apps
      such as Midnight Commander. Shared library lives in libslang2.
    '';
    homepage = "https://www.jedsoft.org/slang/";
  };
})
