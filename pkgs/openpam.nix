{
  sources,
  mkPackage,
  hostPkgs,
  spec,
}:

let
  revision = "6";
  debVersion = "${sources.openpam.version}-${revision}";
in
mkPackage (finalAttrs: {
  inherit (sources.openpam) pname version src;
  inherit revision;
  buildSystem = "autotools";
  isLibrary = true;
  devPackageName = "libopenpam-dev";

  nativeBuildInputs = [ hostPkgs.pkg-config ];

  configureFlags = [
    "--with-modules-dir=${spec.defaultPrefix}/lib/pam"
    "--with-pam-unix"
  ];

  postPatch = ''
    substituteInPlace lib/libpam/openpam_constants.c \
      --replace-fail '#ifdef OPENPAM_MODULES_DIRECTORY' '#ifdef OPENPAM_MODULES_DIR' \
      --replace-fail 'OPENPAM_MODULES_DIRECTORY,' 'OPENPAM_MODULES_DIR,'
  '';

  postInstall = ''
    mkdir -p "$out/etc/pam.d"
    cat > "$out/etc/pam.d/other" <<'EOF'
    # other: auth account password session
    auth       required       pam_deny.so
    account    required       pam_deny.so
    password   required       pam_deny.so
    session    required       pam_deny.so
    EOF
    chmod 0644 "$out/etc/pam.d/other"
  '';

  debian = {
    control = {
      Name = "OpenPAM";
      Package = "libpam2";
      Priority = "required";
      Section = "Security";
      Provides = [
        "openpam"
        "libopenpam"
        "pam (= ${debVersion})"
        "pam-modules (= ${debVersion})"
        "libpam-modules (= ${debVersion})"
      ];
      Replaces = [
        "openpam"
        "libopenpam"
        "pam"
        "pam-modules"
        "libpam-modules"
      ];
      Breaks = [
        "shell-cmds (<< 118-8)"
        "system-cmds (<< 433.8-15)"
      ];
    };
    conffiles = [
      "/etc/pam.d/other"
    ];
    scripts.postinst = ''
      #!/bin/sh
      set -e
      for d in /private/etc /etc/pam.d ${spec.defaultPrefix}/lib ${spec.defaultPrefix}/lib/pam; do
        [ -d "$d" ] && chmod go-w "$d" || true
      done
    '';
  };

  meta = {
    description = "Open-source Pluggable Authentication Modules library";
    longDescription = ''
      Open-source Pluggable Authentication Modules (PAM) library and standard
      modules (pam_unix, pam_permit, pam_deny).
    '';
    homepage = "https://www.openpam.org/";
  };
})
