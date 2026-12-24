{
  sources,
  mkPackage,
  bzip2,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.unzip) pname version src;
  revision = "1";
  dontConfigure = true;

  targetDeps = [ bzip2 ];

  postPatch = ''
    substituteInPlace unix/Makefile \
      --replace-fail 'STRIP = strip' 'STRIP = true'
    substituteInPlace unix/unix.c \
      --replace-fail '#ifdef NO_DIR' '#if 0'
  '';

  buildPhase = ''
    runHook preBuild
    make -f unix/Makefile -j"$NIX_BUILD_CORES" \
      CC="$CC" \
      LD="$CC" \
      CF="$CFLAGS $CPPFLAGS -DACORN_FTYPE_NFS -DWILD_STOP_AT_DIR -DLARGE_FILE_SUPPORT -DUNICODE_SUPPORT -DUNICODE_WCHAR -DUTF8_MAYBE_NATIVE -DNO_LCHMOD -DDIRENT -DHAVE_DIRENT_H -DHAVE_TERMIOS_H -D_MBCS -DNO_WORKING_ISPRINT -DUNIX" \
      LF2="$LDFLAGS" \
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
    Name = "UnZip";
    Priority = "standard";
    Section = "Archiving";
  };

  meta = {
    description = "Decompressor for .zip archives";
    longDescription = ''
      Info-ZIP utility for listing, testing, and extracting files from .zip
      archives with bzip2 and UTF-8 filename support.
    '';
    homepage = "https://infozip.sourceforge.net/UnZip.html";
  };
})
