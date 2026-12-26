{
  lib,
  sources,
  mkPackage,
  hostPkgs,
  spec,
}:

mkPackage {
  inherit (sources.mobileterminal) pname src;
  version = "2.3.1";
  revision = "1";
  dontConfigure = true;
  stripMachO = false;
  signMachO = false;

  nativeBuildInputs = [
    hostPkgs.gnumake
    hostPkgs.ldid
  ];

  buildPhase = ''
    runHook preBuild
    unset CFLAGS OBJCFLAGS LDFLAGS
    make -j"$NIX_BUILD_CORES" all \
      VERBOSE=1 \
      CC="$CC" \
      STRIP="$STRIP" \
      LDID="${lib.getExe hostPkgs.ldid}"
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/Applications" "$out${spec.defaultPrefix}/bin"
    cp -a build/Terminal.app "$out/Applications/"
    install -m 0755 build/mterm "$out${spec.defaultPrefix}/bin/mterm"
    runHook postInstall
  '';

  debian = {
    control = {
      Name = "MobileTerminal";
      Section = "Terminal_Support";
      Author = spec.maintainer;
      Provides = [ "com.googlecode.mobileterminal" ];
      Replaces = [ "com.googlecode.mobileterminal" ];
      Conflicts = [ "com.googlecode.mobileterminal" ];
    };
    scripts = {
      postinst = ''
        #!/bin/sh
        mkdir -p /var/mobileterm/themes /var/mobileterm/fonts
        chown -R mobile:mobile /var/mobileterm >/dev/null 2>&1 || true
        chmod 0755 /var/mobileterm /var/mobileterm/themes /var/mobileterm/fonts >/dev/null 2>&1 || true
        su mobile -c uicache >/dev/null 2>&1 || uicache >/dev/null 2>&1 || true
        exit 0
      '';
      postrm = ''
        #!/bin/sh
        su mobile -c uicache >/dev/null 2>&1 || uicache >/dev/null 2>&1 || true
        exit 0
      '';
    };
  };

  meta = {
    description = "Terminal emulator for iOS";
    longDescription = ''
      Terminal emulator with xterm-256color support, tabs, scrollback,
      configurable profiles, and the mterm control utility.
    '';
    homepage = "https://github.com/aalx0451/mobileterminal";
  };
}
