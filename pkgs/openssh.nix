{
  sources,
  mkPackage,
  libressl,
  zlib,
  libedit,
  ncurses,
  openpam,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.openssh) pname version src;
  revision = "5";
  buildSystem = "autotools";

  postPatch = ''
    substituteInPlace Makefile.in \
      --replace-fail '4711' '0711'
    substituteInPlace configure \
      --replace-fail $'WARNING: cross compiling: assuming no" >&2;}\n\t select_works_with_rlimit=no' $'WARNING: cross compiling: assuming yes" >&2;}\n\t select_works_with_rlimit=yes'
  '';

  targetDeps = [
    libressl
    zlib
    libedit
    ncurses
    openpam
  ];
  runtimeDeps = [
    libressl
    libedit
    ncurses
    openpam
  ];

  cppflags = [ "-DBIND_8_COMPAT" ];

  configureFlags = [
    "--sysconfdir=/etc/ssh"
    "--with-ssl-dir=${libressl}${spec.defaultPrefix}"
    "--with-zlib=${zlib}${spec.defaultPrefix}"
    "--with-libedit=${libedit}${spec.defaultPrefix}"
    "--with-privsep-path=/var/empty"
    "--with-privsep-user=_sshd"
    "--with-sandbox=rlimit"
    "--disable-strip"
    "--with-pam"
  ];

  installFlags = [
    "sysconfdir=/etc/ssh"
  ];

  postInstall = ''
    mkdir -p "$out/etc/pam.d" "$out/Library/LaunchDaemons"
    cat > "$out/etc/pam.d/sshd" <<'EOF'
    # sshd: auth account password session
    auth       required       pam_unix.so
    account    required       pam_unix.so
    password   required       pam_unix.so
    session    required       pam_unix.so
    EOF
    chmod 0644 "$out/etc/pam.d/sshd"

    cat > "$out/Library/LaunchDaemons/com.openssh.sshd.plist" <<EOF
    <?xml version="1.0" encoding="UTF-8"?>
    <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
    <plist version="1.0">
    <dict>
      <key>Label</key>
      <string>com.openssh.sshd</string>
      <key>Program</key>
      <string>${spec.defaultPrefix}/sbin/sshd</string>
      <key>ProgramArguments</key>
      <array>
        <string>${spec.defaultPrefix}/sbin/sshd</string>
        <string>-i</string>
      </array>
      <key>SessionCreate</key>
      <true/>
      <key>Sockets</key>
      <dict>
        <key>Listeners</key>
        <dict>
          <key>SockServiceName</key>
          <string>ssh</string>
        </dict>
      </dict>
      <key>inetdCompatibility</key>
      <dict>
        <key>Wait</key>
        <false/>
      </dict>
      <key>StandardErrorPath</key>
      <string>/dev/null</string>
    </dict>
    </plist>
    EOF
    chmod 0644 "$out/Library/LaunchDaemons/com.openssh.sshd.plist"
  '';

  debian.control = {
    Name = "OpenSSH";
    Priority = "standard";
    Section = "Security";
    Provides = [
      "openssh-global-listener"
      "openssh-server"
      "openssh-client"
    ];
    Conflicts = [
      "openssh-global-listener"
      "openssh-server"
      "openssh-client"
    ];
    Replaces = [
      "openssh-global-listener"
      "openssh-server"
      "openssh-client"
      "pam (<= 32.1-4)"
    ];
  };

  debian.conffiles = [
    "/etc/ssh/sshd_config"
    "/etc/ssh/ssh_config"
    "/etc/pam.d/sshd"
  ];

  debian.scripts.postinst = ''
    #!/bin/sh
    set -e
    chmod 4711 ${spec.defaultPrefix}/libexec/ssh-keysign || true
    ${spec.defaultPrefix}/bin/ssh-keygen -A
    if command -v launchctl >/dev/null 2>&1; then
      launchctl load -w /Library/LaunchDaemons/com.openssh.sshd.plist 2>/dev/null || true
    fi
  '';

  meta = {
    description = "Secure shell (SSH) client and server";
    longDescription = ''
      Client and server tools for encrypted remote login and file transfer
      (ssh, scp, sftp, sshd).
    '';
    homepage = "https://www.openssh.com/";
  };
})
