{
  sources,
  mkPackage,
  hostPkgs,
  openpam,
  zlib,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.sudo) pname version src;
  revision = "4";
  buildSystem = "autotools";
  isLibrary = true;

  targetDeps = [
    openpam
    zlib
  ];
  runtimeDeps = [ openpam ];

  env.CC_FOR_BUILD = "${hostPkgs.stdenv.cc}/bin/cc";

  cppflags = [ "-D_PATH_MV=\\\"/bin/mv\\\"" ];

  postPatch = ''
    substituteInPlace src/Makefile.in --replace-fail "04755" "0755"
  '';

  configureFlags = [
    "--with-pam"
    "--disable-root-sudo"
    "--with-env-editor"
    "--with-rundir=/var/run/sudo"
    "--with-vardir=/var/db/sudo"
  ];

  installPhase = ''
    runHook preInstall
    make DESTDIR="$out" install_uid="$(id -u)" install_gid="$(id -g)" install
    mkdir -p "$out/etc/pam.d"
    cat > "$out/etc/pam.d/sudo" <<'EOF'
    # sudo: auth account password session
    auth       required       pam_unix.so
    account    required       pam_unix.so
    password   required       pam_unix.so
    session    required       pam_permit.so
    EOF
    chmod 0644 "$out/etc/pam.d/sudo"
    runHook postInstall
  '';

  debian = {
    control = {
      Name = "sudo";
      Priority = "standard";
      Section = "Administration";
      Replaces = [ "pam (<= 32.1-4)" ];
    };
    conffiles = [
      "/etc/pam.d/sudo"
      "/etc/sudoers"
    ];
    scripts.postinst = ''
      #!/bin/sh
      chmod 4755 ${spec.defaultPrefix}/bin/sudo
    '';
  };

  meta = {
    description = "Execute commands as another user (typically root)";
    longDescription = ''
      Allows permitted users to execute commands as root or another user with
      configurable authentication.
    '';
    homepage = "https://www.sudo.ws/";
  };
})
