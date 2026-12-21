{
  sources,
  mkPackage,
  libiconv,
  libunistring,
  ncurses,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.gettext) pname version src;
  revision = "4";
  buildSystem = "autotools";
  isPresentInSharedCache = true;

  targetDeps = [
    libiconv
    libunistring
    ncurses
  ];
  runtimeDeps = [
    libunistring
    ncurses
  ];

  configureFlags = [
    "--with-libiconv-prefix=${libiconv}${spec.defaultPrefix}"
    "--with-libunistring-prefix=${libunistring}${spec.defaultPrefix}"
    "--disable-c++"
    "--disable-libasprintf"
    "--disable-java"
    "--disable-csharp"
    "--disable-openmp"
    "--disable-acl"
    "--without-emacs"
  ];

  debian.control = {
    Name = "GNU Gettext";
    Priority = "important";
    Section = "System";
  };

  meta = {
    description = "Internationalization and localization utilities and library";
    longDescription = ''
      GNU internationalization tools for extracting, merging, compiling, and
      applying translated message catalogs.
    '';
    homepage = "https://www.gnu.org/software/gettext/";
  };
})
