{
  sources,
  mkPackage,
  gettext,
  libiconv,
  gmp,
  spec,
}:

let
  binUtils = [
    "basename"
    "cat"
    "chgrp"
    "chmod"
    "chown"
    "cp"
    "date"
    "dd"
    "df"
    "dir"
    "dirname"
    "echo"
    "false"
    "kill"
    "link"
    "ln"
    "ls"
    "mkdir"
    "mknod"
    "mktemp"
    "mv"
    "nice"
    "pwd"
    "readlink"
    "rm"
    "rmdir"
    "sleep"
    "stty"
    "sync"
    "touch"
    "true"
    "uname"
    "vdir"
  ];
in
mkPackage (finalAttrs: {
  inherit (sources.coreutils) pname version src;
  revision = "3";
  buildSystem = "autotools";

  env.FORCE_UNSAFE_CONFIGURE = "1";

  postPatch = ''
    substituteInPlace lib/renameatu.c \
      --replace-fail '#include <stdio.h>' $'#include <stdio.h>\n#include <string.h>'
  '';

  targetDeps = [
    gettext
    libiconv
    gmp
  ];
  runtimeDeps = [
    gmp
  ];

  configureFlags = [
    "--with-libiconv-prefix=${libiconv}${spec.defaultPrefix}"
    "--with-libintl-prefix=${gettext}${spec.defaultPrefix}"
    "--without-selinux"
    "--disable-acl"
    "--disable-year2038"
    "fu_cv_sys_stat_statfs2_bsize=yes"
  ];

  postInstall = ''
    mkdir -p "$out/bin"
    for cmd in ${toString binUtils}; do
      if [ -e "$out${spec.defaultPrefix}/bin/$cmd" ]; then
        mv "$out${spec.defaultPrefix}/bin/$cmd" "$out/bin/$cmd"
        ln -s "/bin/$cmd" "$out${spec.defaultPrefix}/bin/$cmd"
      fi
    done
  '';

  debian.control = {
    Name = "GNU Core Utilities";
    Priority = "required";
    Section = "Utilities";
    Provides = [ "coreutils-bin" ];
    Replaces = [ "coreutils-bin" ];
  };

  meta = {
    description = "GNU core file, shell, and text utilities";
    longDescription = ''
      Essential GNU command-line utilities for file, shell, and text manipulation.
    '';
    homepage = "https://www.gnu.org/software/coreutils/";
  };
})
