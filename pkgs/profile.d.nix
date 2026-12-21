{
  lib,
  mkPackage,
  spec,
}:

let
  extraPath = lib.optionalString (
    spec.defaultPrefix != "/usr"
  ) "${spec.defaultPrefix}/sbin:${spec.defaultPrefix}/bin:";

  profile = ''
    export PATH='${extraPath}/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin'
    export TMPDIR='/tmp'
    export PS1='\h:\w \u\$ '
    umask 022

    if [ -d /etc/profile.d ]; then
      for i in /etc/profile.d/*.sh; do
        if [ -r "$i" ]; then
          . "$i"
        fi
      done
      unset i
    fi
  '';

  zprofile = ''
    emulate sh -c '. /etc/profile'
  '';
in
mkPackage {
  pname = "profile.d";
  version = "1";
  revision = "1";
  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/etc/profile.d"
    cat > "$out/etc/profile" <<'EOF'
    ${profile}EOF
    cat > "$out/etc/zprofile" <<'EOF'
    ${zprofile}EOF
    chmod 0644 "$out/etc/profile" "$out/etc/zprofile"
    runHook postInstall
  '';

  debian = {
    control = {
      Name = "Shell Profile Configuration";
      Priority = "required";
      Section = "System";
    };
    conffiles = [
      "/etc/profile"
      "/etc/zprofile"
    ];
  };

  meta = {
    description = "System shell profile configuration and /etc/profile.d support";
    longDescription = ''
      Installs /etc/profile, /etc/zprofile, and /etc/profile.d integration for
      login shells on iOS.
    '';
  };
}
