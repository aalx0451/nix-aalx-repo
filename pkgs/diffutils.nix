{
  sources,
  mkPackage,
  gettext,
  libiconv,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.diffutils) pname version src;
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
    "gl_cv_func_strcasecmp_works=yes"
  ];

  debian.control = {
    Name = "GNU Diffutils";
    Priority = "required";
    Section = "Utilities";
  };

  meta = {
    description = "File comparison utilities";
    longDescription = ''
      Tools for comparing files and directories: diff, diff3, sdiff, and cmp.
    '';
    homepage = "https://www.gnu.org/software/diffutils/";
  };
})
