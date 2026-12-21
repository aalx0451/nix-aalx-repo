{
  sources,
  mkPackage,
  gettext,
  libiconv,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.findutils) pname version src;
  revision = "1";
  buildSystem = "autotools";

  targetDeps = [
    gettext
    libiconv
  ];
  runtimeDeps = [
  ];

  configureFlags = [
    "--with-libiconv-prefix=${libiconv}${spec.defaultPrefix}"
    "--with-libintl-prefix=${gettext}${spec.defaultPrefix}"
    "--disable-year2038"
    "--localstatedir=/var/lib/locate"
  ];

  debian.control = {
    Name = "GNU Findutils";
    Priority = "required";
    Section = "Utilities";
  };

  meta = {
    description = "File search and locate utilities";
    longDescription = ''
      Utilities for searching directory hierarchies and running commands over
      matching paths: find, xargs, locate, and updatedb.
    '';
    homepage = "https://www.gnu.org/software/findutils/";
  };
})
