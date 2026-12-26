{
  sources,
  mkPackage,
  hostPkgs,
  openpam,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.cronie) pname version src;
  revision = "1";
  buildSystem = "autotools";

  nativeBuildInputs = [
    hostPkgs.autoreconfHook
  ];

  targetDeps = [ openpam ];
  runtimeDeps = [ openpam ];

  postPatch = ''
    substituteInPlace src/env.c \
      --replace-fail '#if defined(BSD)' '#if defined(BSD) || defined(__APPLE__)'
    substituteInPlace src/popen.c \
      --replace-fail 'if (execvpe(argv[0], argv, jobenv) < 0) {' \
        'extern char **environ; environ = jobenv; if (execvp(argv[0], argv) < 0) {'
  '';

  configureFlags = [
    "--sysconfdir=/etc"
    "--localstatedir=/var"
    "--with-pam"
    "--without-selinux"
    "--without-audit"
    "--without-inotify"
    "--disable-anacron"
  ];

  postInstall = ''
    mkdir -p "$out/etc/pam.d" "$out/Library/LaunchDaemons" "$out/var/spool/cron"
    cat > "$out/etc/pam.d/crond" <<'EOF'
    # crond: auth account password session
    auth       required       pam_permit.so
    account    required       pam_permit.so
    password   required       pam_permit.so
    session    required       pam_permit.so
    EOF
    chmod 0644 "$out/etc/pam.d/crond"

    cat > "$out/Library/LaunchDaemons/com.cronie.crond.plist" <<EOF
    <?xml version="1.0" encoding="UTF-8"?>
    <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
    <plist version="1.0">
    <dict>
      <key>Label</key>
      <string>com.cronie.crond</string>
      <key>ProgramArguments</key>
      <array>
        <string>${spec.defaultPrefix}/sbin/crond</string>
        <string>-n</string>
      </array>
      <key>RunAtLoad</key>
      <true/>
      <key>KeepAlive</key>
      <true/>
    </dict>
    </plist>
    EOF
    chmod 0644 "$out/Library/LaunchDaemons/com.cronie.crond.plist"
  '';

  debian = {
    control = {
      Name = "Cronie";
      Version = "1:${sources.cronie.version}-1";
      Priority = "important";
      Section = "Administration";
      Provides = [ "cron" "cron-daemon" ];
    };
    conffiles = [
      "/etc/pam.d/crond"
    ];
  };

  meta = {
    description = "Cron daemon and crontab utility";
    longDescription = ''
      Schedules recurring commands using standard crontab syntax with crond and
      crontab utilities.
    '';
    homepage = "https://github.com/cronie-crond/cronie";
  };
})
