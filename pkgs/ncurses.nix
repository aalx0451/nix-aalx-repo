{
  sources,
  mkPackage,
  hostPkgs,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.ncurses) pname version src;
  revision = "2";
  buildSystem = "autotools";
  isPresentInSharedCache = true;
  sharedCacheLibs = [ "libncurses" ];

  nativeBuildInputs = [ hostPkgs.ncurses ];

  dontDisableStatic = true;
  configureFlags = [
    "--with-build-cc=${hostPkgs.stdenv.cc}/bin/cc"
    "--disable-stripping"
    "--without-shared"
    "--with-normal"
    "--without-debug"
    "--without-ada"
    "--without-cxx-binding"
    "--without-tests"
    "--without-manpages"
    "--enable-widec"
    "--enable-overwrite"
    "--enable-pc-files"
    "--with-pkg-config-libdir=${spec.defaultPrefix}/lib/pkgconfig"
  ];

  postConfigure = ''
    substituteInPlace include/ncurses_cfg.h \
      --replace-fail "#define NCURSES_OSPEED_COMPAT 1" "#define NCURSES_OSPEED_COMPAT 0"
  '';

  postInstall = ''
    for lib in ncurses form menu panel; do
      if [ -f "$out${spec.defaultPrefix}/lib/lib''${lib}w.a" ]; then
        ln -s "lib''${lib}w.a" "$out${spec.defaultPrefix}/lib/lib''${lib}.a"
      fi
    done
    ln -s libncursesw.a "$out${spec.defaultPrefix}/lib/libtinfo.a"
    ln -s libncursesw.a "$out${spec.defaultPrefix}/lib/libcurses.a"
  '';

  debian.control = {
    Name = "ncurses";
    Priority = "required";
    Section = "System";
    Breaks = [ "bash (<< 5.3)" ];
  };

  meta = {
    description = "Terminal handling library and terminfo database";
    longDescription = ''
      Terminal capability database (terminfo) and C library for building
      terminal-independent text user interfaces.
    '';
    homepage = "https://invisible-island.net/ncurses/";
  };
})
