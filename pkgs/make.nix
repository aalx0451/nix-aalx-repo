{
  sources,
  mkPackage,
  hostPkgs,
  gettext,
  libiconv,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.make) pname version src;
  revision = "1";
  buildSystem = "autotools";

  nativeBuildInputs = [ hostPkgs.gettext ];
  targetDeps = [
    gettext
    libiconv
  ];

  configureFlags = [
    "--with-libiconv-prefix=${libiconv}${spec.defaultPrefix}"
    "--with-libintl-prefix=${gettext}${spec.defaultPrefix}"
    "--without-guile"
  ];

  debian.control = {
    Name = "GNU Make";
    Priority = "important";
    Section = "Development";
  };

  meta = {
    description = "Tool for controlling generation of executables and targets";
    longDescription = ''
      GNU Make determines which parts of a project need rebuilding and runs the
      commands described in Makefiles.
    '';
    homepage = "https://www.gnu.org/software/make/";
  };
})
