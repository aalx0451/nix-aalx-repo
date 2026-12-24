{
  sources,
  mkPackage,
  ncurses,
  pcre2,
}:

mkPackage (finalAttrs: {
  inherit (sources.less) pname version src;
  revision = "1";
  buildSystem = "autotools";

  targetDeps = [
    ncurses
    pcre2
  ];
  runtimeDeps = [
    ncurses
    pcre2
  ];

  configureFlags = [
    "--with-regex=pcre2"
  ];

  debian.control = {
    Name = "less";
    Priority = "important";
    Section = "Utilities";
  };

  meta = {
    description = "Pager program similar to more";
    longDescription = ''
      Terminal pager for viewing files and command output with forward and
      backward scrolling, search, and regular-expression matching via PCRE2.
    '';
    homepage = "https://www.greenwoodsoftware.com/less/";
  };
})
