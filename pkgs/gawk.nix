{
  sources,
  mkPackage,
  gettext,
  libiconv,
  gmp,
  mpfr,
  readline,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.gawk) pname version src;
  revision = "1";
  buildSystem = "autotools";

  postPatch = ''
    substituteInPlace builtin.c \
      --replace-fail '#include "awk.h"' $'#include "awk.h"\n#include <sys/time.h>'
    substituteInPlace posix/gawkmisc.c \
      --replace-fail '#include <spawn.h>' $'#include <spawn.h>\n#include <mach-o/dyld.h>'
  '';

  targetDeps = [
    gettext
    libiconv
    gmp
    mpfr
    readline
  ];
  runtimeDeps = [
    gmp
    mpfr
    readline
  ];

  configureFlags = [
    "--with-libiconv-prefix=${libiconv}${spec.defaultPrefix}"
    "--with-libintl-prefix=${gettext}${spec.defaultPrefix}"
    "--with-gmp=${gmp}${spec.defaultPrefix}"
    "--with-mpfr=${mpfr}${spec.defaultPrefix}"
    "--with-readline=${readline}${spec.defaultPrefix}"
  ];

  debian.control = {
    Name = "GNU Awk";
    Priority = "important";
    Section = "Utilities";
  };

  meta = {
    description = "GNU implementation of the AWK text-processing language";
    longDescription = ''
      GNU AWK interpreter with POSIX compatibility and extensions for structured
      text processing and field-based reporting.
    '';
    homepage = "https://www.gnu.org/software/gawk/";
  };
})
