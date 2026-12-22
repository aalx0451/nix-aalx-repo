{
  sources,
  mkPackage,
  ncurses,
  openpam,
}:

mkPackage (finalAttrs: {
  inherit (sources.screen) pname version src;
  revision = "2";
  buildSystem = "autotools";

  postPatch = ''
    substituteInPlace pty.c \
      --replace-fail '#include "config.h"' $'#include "config.h"\n#include <util.h>'
  '';

  targetDeps = [
    ncurses
    openpam
  ];
  runtimeDeps = [
    ncurses
    openpam
  ];

  configureFlags = [
    "--enable-pam"
  ];

  debian.control = {
    Name = "GNU Screen";
    Priority = "important";
    Section = "Terminal_Support";
  };

  meta = {
    description = "Full-screen terminal multiplexer";
    longDescription = ''
      Terminal multiplexer allowing multiple persistent shell sessions inside a
      single SSH connection with detach and reattach support.
    '';
    homepage = "https://www.gnu.org/software/screen/";
  };
})
