{
  sources,
  mkPackage,
  hostPkgs,
  autoconf,
}:

mkPackage (finalAttrs: {
  inherit (sources.automake) pname version src;
  revision = "1";
  buildSystem = "autotools";

  nativeBuildInputs = [
    hostPkgs.autoconf
    hostPkgs.m4
    hostPkgs.perl
  ];
  runtimeDeps = [ autoconf ];

  debian.control = {
    Name = "Automake";
    Section = "Development";
  };

  meta = {
    description = "Tool for generating GNU Standards-compliant Makefiles";
    longDescription = ''
      Generates Makefile.in files from concise Makefile.am descriptions for use
      with Autoconf configure scripts.
    '';
    homepage = "https://www.gnu.org/software/automake/";
  };
})
