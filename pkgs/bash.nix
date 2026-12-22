{
  sources,
  mkPackage,
  hostPkgs,
  ncurses,
  libiconv,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.bash) pname version src;
  revision = "4";
  buildSystem = "autotools";

  env.CC_FOR_BUILD = "${hostPkgs.stdenv.cc}/bin/cc -std=gnu11";

  targetDeps = [
    ncurses
    libiconv
  ];
  runtimeDeps = [
    ncurses
  ];

  configureFlags = [
    "--without-bash-malloc"
    "--disable-nls"
    "bash_cv_job_control_missing=present"
    "bash_cv_sys_named_pipes=present"
    "bash_cv_dev_fd=standard"
    "bash_cv_getcwd_malloc=yes"
  ];

  postInstall = ''
    mkdir -p "$out/bin"
    ln -s ${spec.defaultPrefix}/bin/bash "$out/bin/bash"
    ln -s ${spec.defaultPrefix}/bin/bash "$out/bin/sh"
  '';

  debian.control = {
    Name = "GNU Bash";
    Priority = "required";
    Section = "Terminal_Support";
  };

  meta = {
    description = "GNU Bourne-Again SHell";
    longDescription = ''
      GNU Bourne-Again SHell providing interactive line editing, job control,
      shell functions, and POSIX sh compatibility.
    '';
    homepage = "https://www.gnu.org/software/bash/";
  };
})
