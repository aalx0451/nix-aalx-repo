{
  sources,
  mkPackage,
  ncurses,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.oksh) pname version src;
  revision = "1";
  buildSystem = "generic";

  postPatch = ''
    substituteInPlace configure \
      --replace-fail './conftest' 'true' \
      --replace-fail 'os=`uname -s`' 'os=Darwin' \
      --replace-fail 'stripopt="-s"' 'stripopt=""' \
      --replace-fail '$cc $cflags -o conftest.o -c conftest.c' '$cc $cflags $CPPFLAGS -o conftest.o -c conftest.c'
    substituteInPlace emacs.c \
      --replace-fail $'#ifndef SMALL\n\t\tif (cur_term == NULL' $'#if !defined(SMALL) && !defined(NO_CURSES)\n\t\tif (cur_term == NULL'
  '';

  targetDeps = [ ncurses ];
  runtimeDeps = [ ncurses ];

  configurePhase = ''
    runHook preConfigure
    ./configure --prefix=${spec.defaultPrefix} --enable-curses
    runHook postConfigure
  '';

  installFlags = [ "DESTDIR=$(out)" ];

  debian.control = {
    Name = "oksh";
    Section = "Terminal_Support";
  };

  meta = {
    description = "Portable OpenBSD Korn shell";
    longDescription = ''
      Portable version of the OpenBSD Korn shell (ksh) with POSIX compliance,
      interactive editing, and minimal footprint.
    '';
    homepage = "https://github.com/ibara/oksh";
  };
})
