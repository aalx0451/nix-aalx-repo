{
  sources,
  mkPackage,
  hostPkgs,
  pcre2,
  gettext,
  libiconv,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.grep) pname version src;
  revision = "1";
  buildSystem = "autotools";

  nativeBuildInputs = [ hostPkgs.pkg-config ];
  targetDeps = [
    pcre2
    gettext
    libiconv
  ];
  runtimeDeps = [
    pcre2
  ];

  configureFlags = [
    "--with-libiconv-prefix=${libiconv}${spec.defaultPrefix}"
    "--with-libintl-prefix=${gettext}${spec.defaultPrefix}"
  ];

  debian.control = {
    Name = "GNU Grep";
    Priority = "required";
    Section = "Utilities";
  };

  meta = {
    description = "Search files for lines matching regular expressions";
    longDescription = ''
      GNU grep, egrep, and fgrep utilities supporting basic, extended, fixed, and
      Perl-compatible (PCRE2) regular expressions.
    '';
    homepage = "https://www.gnu.org/software/grep/";
  };
})
