{
  sources,
  mkPackage,
}:

mkPackage (finalAttrs: {
  inherit (sources.gzip) pname version src;
  revision = "1";
  buildSystem = "autotools";

  debian.control = {
    Name = "GNU Gzip";
    Priority = "required";
    Section = "Archiving";
  };

  meta = {
    description = "GNU file compression utility";
    longDescription = ''
      Standard Unix lossless compression utility (gzip, gunzip, zcat) and
      companion scripts for working with .gz files.
    '';
    homepage = "https://www.gnu.org/software/gzip/";
  };
})
