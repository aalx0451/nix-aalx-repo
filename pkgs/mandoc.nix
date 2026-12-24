{
  sources,
  mkPackage,
  zlib,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.mandoc) pname version src;
  revision = "1";

  targetDeps = [ zlib ];

  preConfigure = ''
    cat > configure.local <<EOF
    PREFIX=${spec.defaultPrefix}
    MANDIR=${spec.defaultPrefix}/share/man
    BINM_MAN=man
    BINM_APROPOS=apropos
    BINM_WHATIS=whatis
    BINM_MAKEWHATIS=makewhatis
    MANM_MAN=man
    MANM_MDOC=mdoc
    MANM_ROFF=roff
    MANM_EQN=eqn
    MANM_TBL=tbl
    AR="$AR"
    CC="$CC"
    CFLAGS="$CFLAGS $CPPFLAGS"
    LDFLAGS="$LDFLAGS"
    INSTALL_PROGRAM="install -m 0755"
    INSTALL_DATA="install -m 0644"
    INSTALL_MAN="install -m 0644"
    OSNAME="iOS 6"
    HAVE_WCHAR=1
    HAVE_ISBLANK=1
    HAVE_ENDIAN=0
    HAVE_SYS_ENDIAN=0
    HAVE_NTOHL=1
    HAVE_NANOSLEEP=1
    HAVE_STRTONUM=0
    HAVE_STRSEP=1
    HAVE_REALLOCARRAY=0
    HAVE_RECALLOCARRAY=0
    HAVE_GETPROGNAME=1
    HAVE_ERR=1
    HAVE_OHASH=0
    HAVE_MMAP=1
    HAVE_O_DIRECTORY=1
    HAVE_PATH_MAX=1
    HAVE_PLEDGE=0
    HAVE_PROGNAME=1
    HAVE_SANDBOX_INIT=0
    HAVE_STRCASESTR=1
    HAVE_STRINGLIST=1
    HAVE_STRLCAT=1
    HAVE_STRLCPY=1
    HAVE_STRNDUP=1
    HAVE_STRPTIME=1
    HAVE_VASPRINTF=1
    HAVE_SQLITE3=0
    EOF
  '';

  configurePhase = ''
    runHook preConfigure
    ./configure
    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild
    make -j"$NIX_BUILD_CORES"
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    make DESTDIR="$out" install
    runHook postInstall
  '';

  debian.control = {
    Name = "mandoc";
    Priority = "important";
    Section = "Documentation";
    Provides = [ "man" "man-db" ];
  };

  meta = {
    description = "BSD mandoc compiler and man page viewer";
    longDescription = ''
      Suite of tools compiling mdoc, man, tbl, and eqn manual pages, including
      man, apropos, whatis, and makewhatis for reading installed documentation.
    '';
    homepage = "https://mandoc.bsd.lv/";
  };
})
