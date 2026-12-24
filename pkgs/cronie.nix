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

  cflags = [ "-std=gnu89" "-Wno-incompatible-function-pointer-types" ];

  postPatch = ''
    substituteInPlace configure.ac \
      --replace-fail 'AC_MSG_ERROR(Could not compile and run even a trivial ANSI C program - check CC.))' 'AC_MSG_RESULT(yes (cross)))' \
      --replace-fail 'LIBPAM="-lpam -lpam_misc"' 'LIBPAM="-lpam"'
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
