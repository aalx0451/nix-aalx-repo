{
  sources,
  mkPackage,
  libiconv,
}:

mkPackage (finalAttrs: {
  inherit (sources.m4) pname version src;
  revision = "4";
  buildSystem = "autotools";

  targetDeps = [ libiconv ];

  debian.control = {
    Name = "GNU M4";
    Priority = "important";
    Section = "Scripting";
  };

  meta = {
    description = "Traditional Unix macro processor";
    longDescription = ''
      GNU implementation of the Unix macro processor, used heavily by Autoconf,
      Automake, Bison, and Flex.
    '';
    homepage = "https://www.gnu.org/software/m4/";
  };
})
