{
  sources,
  mkPackage,
}:

mkPackage (finalAttrs: {
  inherit (sources.expat) pname version src;
  revision = "1";
  buildSystem = "autotools";
  isLibrary = true;

  configureFlags = [
    "--without-docbook"
    "--without-examples"
    "--without-tests"
  ];

  debian.control = {
    Name = "Expat";
    Priority = "standard";
    Section = "Development";
  };

  meta = {
    description = "Stream-oriented XML parser library and xmlwf tool";
    longDescription = ''
      Fast, non-validating C XML parser that notifies applications of document
      structure via callbacks. Includes the xmlwf well-formedness checker.
    '';
    homepage = "https://libexpat.github.io/";
  };
})
