{
  sources,
  mkPackage,
  spec,
}:

mkPackage (finalAttrs: {
  pname = "7zz";
  inherit (sources."7zip") version src;
  revision = "1";
  useLibcxx = true;
  dontConfigure = true;

  postPatch = ''
    substituteInPlace CPP/Windows/FileIO.cpp \
      --replace-fail 'if (futimens(_handle, times) == 0)' 'if (false)'
    substituteInPlace CPP/Windows/FileDir.cpp \
      --replace-fail '#include <utime.h>' '#include <utime.h>' \
      --replace-fail 'return utimensat(AT_FDCWD, path, times, flags) == 0;' '{ struct utimbuf ub; ub.actime = times[0].tv_sec; ub.modtime = times[1].tv_sec; return utime(path, &ub) == 0; }' \
      --replace-fail 'AT_SYMLINK_NOFOLLOW' '1'
    substituteInPlace CPP/Windows/FileFind.cpp \
      --replace-fail 'int res = fstatat(dirfd(_dir), de.Name, &st, followLink ? 0 : AT_SYMLINK_NOFOLLOW);' 'const FString fullPath = _wildcard + de.Name; int res = followLink ? stat(fullPath, &st) : lstat(fullPath, &st);'
  '';

  buildPhase = ''
    runHook preBuild
    make -C CPP/7zip/Bundles/Alone2 -f makefile.gcc -j"$NIX_BUILD_CORES" \
      CC="$CC" \
      CXX="$CXX" \
      CFLAGS_WARN_WALL="-Wall -Wno-switch -Wno-sign-conversion -Wno-deprecated-declarations" \
      CFLAGS_BASE_LIST="-c $CFLAGS -D_7ZIP_LARGE_PAGES -D_REENTRANT -D_FILE_OFFSET_BITS=64 -D_LARGEFILE_SOURCE -DNDEBUG" \
      LDFLAGS="$LDFLAGS -lpthread" \
      IS_MACOS=1 \
      DISABLE_RAR_COMPRESS=1
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out${spec.defaultPrefix}/bin"
    install -m 0755 CPP/7zip/Bundles/Alone2/_o/7zz "$out${spec.defaultPrefix}/bin/7zz"
    ln -s 7zz "$out${spec.defaultPrefix}/bin/7z"
    runHook postInstall
  '';

  debian.control = {
    Name = "7-Zip";
    Priority = "standard";
    Section = "Archiving";
    Provides = [ "7zip" "p7zip" ];
  };

  meta = {
    description = "7-Zip file archiver with high compression ratio";
    longDescription = ''
      Command-line 7-Zip archiver (7zz) supporting 7z, xz, bzip2, gzip, tar,
      zip, and many read-only archive formats.
    '';
    homepage = "https://7-zip.org/";
  };
})
