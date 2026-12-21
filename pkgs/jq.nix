{
  sources,
  mkPackage,
}:

mkPackage (finalAttrs: {
  inherit (sources.jq) pname version src;
  revision = "2";
  buildSystem = "autotools";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libjq1";
  libProvides = [ "jq-lib" ];
  libReplaces = [ "jq-lib" ];

  configureFlags = [
    "--with-oniguruma=builtin"
    "--disable-docs"
    "--disable-valgrind"
    "--disable-maintainer-mode"
  ];

  debian.control = {
    Name = "jq";
    Section = "Utilities";
    Author = "Stephen Dolan";
  };

  meta = {
    description = "Command-line JSON processor";
    longDescription = ''
      Slices, filters, maps, and transforms structured JSON data with a concise
      expression language. The shared library lives in libjq1.
    '';
    homepage = "https://jqlang.github.io/jq/";
  };
})
