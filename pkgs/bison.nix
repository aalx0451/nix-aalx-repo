{
  sources,
  mkPackage,
  hostPkgs,
  gettext,
  libiconv,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.bison) pname version src;
  revision = "1";
  buildSystem = "autotools";

  nativeBuildInputs = [
    hostPkgs.m4
    hostPkgs.perl
  ];
  targetDeps = [
    gettext
    libiconv
  ];

  configureFlags = [
    "--with-libiconv-prefix=${libiconv}${spec.defaultPrefix}"
    "--with-libintl-prefix=${gettext}${spec.defaultPrefix}"
  ];

  debian.control = {
    Name = "GNU Bison";
    Section = "Development";
  };

  meta = {
    description = "GNU parser generator (yacc replacement)";
    longDescription = ''
      General-purpose LALR(1), IELR(1), and GLR parser generator compatible with
      traditional yacc grammars.
    '';
    homepage = "https://www.gnu.org/software/bison/";
  };
})
