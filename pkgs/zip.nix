{
  sources,
  mkPackage,
  bzip2,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.zip) pname version src;
  revision = "1";
  dontConfigure = true;

  targetDeps = [ bzip2 ];

  postPatch = ''
    substituteInPlace zip.h \
      --replace-fail '#ifdef ZMEM' '#if 0'
    substituteInPlace fileio.c \
      --replace-fail '#ifdef ZMEM' '#if 0'
    substituteInPlace unix/unix.c \
      --replace-fail '#ifdef NO_DIR' '#if 0'
  '';

  buildPhase = ''
    runHook preBuild
    make -f unix/Makefile -j"$NIX_BUILD_CORES" \
      CC="$CC" \
      LD="$CC" \
      CPP="$CC -E" \
      CFLAGS="$CFLAGS $CPPFLAGS -DLARGE_FILE_SUPPORT -DUNICODE_SUPPORT -DHAVE_DIRENT_H -DDIRENT -DHAVE_TERMIOS_H -DUNIX" \
      LFLAGS2="$LDFLAGS" \
      generic
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    make -f unix/Makefile install \
      prefix="$out${spec.defaultPrefix}" \
      MANDIR="$out${spec.defaultPrefix}/share/man/man1"
    runHook postInstall
  '';

  debian.control = {
    Name = "Zip";
    Priority = "standard";
    Section = "Archiving";
  };

  meta = {
    description = "Archiver for .zip files";
    longDescription = ''
      Info-ZIP compression and file packaging utility compatible with PKZIP
      archives, with bzip2 and large-file support.
    '';
    homepage = "https://infozip.sourceforge.net/Zip.html";
  };
})
