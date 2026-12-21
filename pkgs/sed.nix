{
  sources,
  mkPackage,
}:

mkPackage (finalAttrs: {
  inherit (sources.sed) pname version src;
  revision = "2";
  buildSystem = "autotools";

  cflags = [
    "-Wno-incompatible-function-pointer-types"
  ];

  debian.control = {
    Name = "GNU Sed";
    Priority = "important";
    Section = "Utilities";
  };

  meta = {
    description = "Stream editor for filtering and transforming text";
    longDescription = ''
      GNU stream editor for filtering, substituting, and transforming text
      streams non-interactively.
    '';
    homepage = "https://www.gnu.org/software/sed/";
  };
})
