{
  mkPackage,
  hostPkgs,
  ncurses,
  gnutls,
  zlib,
  gmp,
  sqlite3,
  libiconv,
  spec,
}:

let
  inherit (hostPkgs.emacs-nox) version src;
  pname = "emacs";

  hostEmacsTools = hostPkgs.stdenv.mkDerivation {
    pname = "emacs-host-tools";
    inherit version src;
    nativeBuildInputs = [
      hostPkgs.pkg-config
      hostPkgs.autoconf
      hostPkgs.automake
      hostPkgs.texinfo
    ];
    buildInputs = [ hostPkgs.ncurses ];
    preConfigure = ''
      if [ ! -f configure ]; then
        ./autogen.sh
      fi
    '';
    configureFlags = [
      "--without-x"
      "--without-ns"
      "--without-gnutls"
      "--without-sqlite3"
      "--without-xml2"
      "--without-tree-sitter"
      "--without-all"
      "--with-dumping=none"
    ];
    buildPhase = ''
      make -C lib -j"$NIX_BUILD_CORES"
      make -C lib-src make-docfile make-fingerprint
    '';
    installPhase = ''
      install -Dm755 lib-src/make-docfile "$out/bin/make-docfile"
      install -Dm755 lib-src/make-fingerprint "$out/bin/make-fingerprint"
    '';
  };
in
mkPackage {
  inherit pname version src;
  revision = "1";
  buildSystem = "autotools";

  nativeBuildInputs = [
    hostPkgs.pkg-config
    hostPkgs.autoconf
    hostPkgs.automake
    hostPkgs.texinfo
    hostPkgs.emacs-nox
  ];
  targetDeps = [
    ncurses
    gnutls
    zlib
    gmp
    sqlite3
    libiconv
  ];
  runtimeDeps = [
    ncurses
    gnutls
    gmp
  ];

  preConfigure = ''
    if [ ! -f configure ]; then
      ./autogen.sh
    fi
  '';

  postPatch = ''
    substituteInPlace src/Makefile.in \
      --replace-fail '$(libsrc)/make-docfile$(EXEEXT)' '${hostEmacsTools}/bin/make-docfile' \
      --replace-fail '$(libsrc)/make-docfile' '${hostEmacsTools}/bin/make-docfile' \
      --replace-fail '$(libsrc)/make-fingerprint$(EXEEXT)' '${hostEmacsTools}/bin/make-fingerprint' \
      --replace-fail '${hostEmacsTools}/bin/make-docfile ${hostEmacsTools}/bin/make-fingerprint:' 'host-doc-tools-unused:' \
      --replace-fail 'EMACS="../$(bootstrap_exe)"' 'EMACS="${hostPkgs.emacs-nox}/bin/emacs"' \
      --replace-fail 'EMACS="$(bootstrap_exe)"' 'EMACS="${hostPkgs.emacs-nox}/bin/emacs"'
    substituteInPlace lisp/Makefile.in \
      --replace-warn 'EMACS = ../src/emacs' 'EMACS = ${hostPkgs.emacs-nox}/bin/emacs' \
      --replace-fail '-l $(lisp)/emacs-lisp/loaddefs-gen.elc' '--eval "(setq lisp-directory \"$(lisp)/\" source-directory \"$(top_srcdir)/\" data-directory \"$(top_srcdir)/etc/\")" -l $(lisp)/emacs-lisp/loaddefs-gen.elc'
    substituteInPlace Makefile.in \
      --replace-fail '$(MAKE) sanity-check make-target=all' '@:' \
      --replace-warn 'EMACS=src/emacs' 'EMACS=${hostPkgs.emacs-nox}/bin/emacs'
    substituteInPlace admin/unidata/Makefile.in \
      --replace-fail 'emacs = "''${EMACS}" -batch --no-site-file --no-site-lisp' 'emacs = "''${EMACS}" -batch --no-site-file --no-site-lisp --eval "(setq data-directory \"../../etc/\" source-directory \"../../\")"'
  '';

  makeFlags = [
    "EMACS=${hostPkgs.emacs-nox}/bin/emacs"
  ];

  installFlags = [
    "EMACS=emacs"
  ];

  postInstall = ''
    # Drop Lisp source files when their byte-compiled .elc counterpart is installed.
    find "$out${spec.defaultPrefix}/share/emacs/${version}/lisp" -type f -name '*.el.gz' | while read -r f; do
      elc="''${f%.el.gz}.elc"
      if [ -f "$elc" ]; then
        rm -f "$f"
      fi
    done
    rm -f "$out${spec.defaultPrefix}/share/emacs/${version}/lisp/ldefs-boot.el"
  '';

  configureFlags = [
    "--without-x"
    "--without-ns"
    "--with-gnutls=yes"
    "--with-sqlite3=yes"
    "--with-xml2=no"
    "--with-tree-sitter=no"
    "--with-mailutils=no"
    "--with-dumping=none"
    "--disable-build-details"
  ];

  debian.control = {
    Name = "GNU Emacs";
    Priority = "optional";
    Section = "Text_Editors";
    Conflicts = [ "com.mc.emacs" ];
  };

  meta = {
    description = "Extensible, customizable Lisp-based text editor";
    longDescription = ''
      Powerful, self-documenting, extensible text editor and Lisp environment
      configured for terminal use with byte-compiled Lisp libraries.
    '';
    homepage = "https://www.gnu.org/software/emacs/";
  };
}
