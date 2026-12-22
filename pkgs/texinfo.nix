{
  sources,
  mkPackage,
  hostPkgs,
  ncurses,
  gettext,
  libiconv,
  spec,
}:

let
  inherit (sources.texinfo) pname version src;

  hostMakedoc = hostPkgs.stdenv.mkDerivation {
    pname = "texinfo-makedoc-host";
    inherit version src;
    nativeBuildInputs = [ hostPkgs.perl ];
    buildInputs = [ hostPkgs.ncurses ];
    buildPhase = ''
      make -C gnulib/lib -j"$NIX_BUILD_CORES"
      make -C info makedoc
    '';
    installPhase = ''
      install -Dm755 info/makedoc "$out/bin/makedoc"
    '';
  };
in
mkPackage {
  inherit pname version src;
  revision = "2";
  buildSystem = "autotools";

  nativeBuildInputs = [
    hostPkgs.perl
    hostPkgs.texinfo
  ];
  targetDeps = [
    ncurses
    gettext
    libiconv
  ];
  runtimeDeps = [
    ncurses
  ];

  postPatch = ''
    substituteInPlace info/Makefile.in \
      --replace-warn '../tools/info/makedoc' '${hostMakedoc}/bin/makedoc'
    substituteInPlace Makefile.in \
      --replace-warn 'SUBDIRS = $(am__append_1) gnulib/lib info' 'SUBDIRS = gnulib/lib info'
  '';

  postConfigure = ''
    printf 'all install check clean distclean:\n\t@:\n' > tools/Makefile
    mkdir -p tools/info
    ln -sf "${hostMakedoc}/bin/makedoc" tools/info/makedoc
  '';

  configureFlags = [
    "--with-libiconv-prefix=${libiconv}${spec.defaultPrefix}"
    "--with-libintl-prefix=${gettext}${spec.defaultPrefix}"
  ];

  debian = {
    control = {
      Name = "GNU Texinfo";
      Priority = "optional";
      Section = "Development";
    };
    triggers = ''
      interest-noawait ${spec.defaultPrefix}/share/info
    '';
    scripts = {
      postinst = ''
        #!/bin/sh
        set -e
        if [ "$1" = "triggered" ] || [ "$1" = "configure" ]; then
          if [ -d ${spec.defaultPrefix}/share/info ] && [ -x ${spec.defaultPrefix}/bin/install-info ]; then
            rm -f ${spec.defaultPrefix}/share/info/dir.tmp
            for f in \
              ${spec.defaultPrefix}/share/info/*.info \
              ${spec.defaultPrefix}/share/info/*.info.gz \
              ${spec.defaultPrefix}/share/info/*.info.bz2 \
              ${spec.defaultPrefix}/share/info/*.info.xz; do
              [ -f "$f" ] || continue
              ${spec.defaultPrefix}/bin/install-info --quiet --dir-file=${spec.defaultPrefix}/share/info/dir.tmp "$f" || true
            done
            if [ -f ${spec.defaultPrefix}/share/info/dir.tmp ]; then
              mv -f ${spec.defaultPrefix}/share/info/dir.tmp ${spec.defaultPrefix}/share/info/dir
            else
              rm -f ${spec.defaultPrefix}/share/info/dir
            fi
          fi
        fi
      '';
      postrm = ''
        #!/bin/sh
        set -e
        if [ "$1" = "remove" ] || [ "$1" = "purge" ]; then
          rm -f ${spec.defaultPrefix}/share/info/dir ${spec.defaultPrefix}/share/info/dir.tmp
        fi
      '';
    };
  };

  meta = {
    description = "GNU documentation system and info reader";
    longDescription = ''
      Official GNU documentation tools including makeinfo, info, and install-info.
    '';
    homepage = "https://www.gnu.org/software/texinfo/";
  };
}
