{
  sources,
  mkPackage,
}:

mkPackage (finalAttrs: {
  inherit (sources.patch) pname version src;
  revision = "1";
  buildSystem = "autotools";

  postPatch = ''
    substituteInPlace lib/renameatu.c \
      --replace-fail '#include <stdio.h>' $'#include <stdio.h>\n#include <string.h>'
  '';

  configureFlags = [
    "--disable-xattr"
    "--disable-year2038"
  ];

  debian.control = {
    Name = "GNU Patch";
    Priority = "standard";
    Section = "Utilities";
  };

  meta = {
    description = "Apply diff files to original files";
    longDescription = ''
      Takes a patch file containing difference listings produced by diff and
      applies those differences to one or more original files.
    '';
    homepage = "https://www.gnu.org/software/patch/";
  };
})
