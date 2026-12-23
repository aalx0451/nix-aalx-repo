{
  mkPackage,
  spec,
}:

mkPackage {
  pname = "aalx-repo-izer";
  version = "1.0";
  revision = "2";
  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;
  stripMachO = false;
  signMachO = false;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/etc/apt/preferences.d" "$out/etc/apt/sources.list.d"
    cat > "$out/etc/apt/preferences.d/${spec.repo.codename}" <<'EOF'
    Package: *
    Pin: release n=${spec.repo.codename}
    Pin-Priority: 1001
    EOF
    cat > "$out/etc/apt/sources.list.d/${spec.repo.codename}.sources" <<'EOF'
    Types: deb
    URIs: https://aalx0451.github.io/nix-aalx-repo
    Suites: /
    Trusted: yes
    EOF
    chmod 0644 "$out/etc/apt/preferences.d/${spec.repo.codename}" "$out/etc/apt/sources.list.d/${spec.repo.codename}.sources"
    runHook postInstall
  '';

  debian = {
    control = {
      Name = "aalx0451's Repo Pin";
      Priority = "optional";
      Section = "Packaging";
    };
    conffiles = [
      "/etc/apt/preferences.d/${spec.repo.codename}"
      "/etc/apt/sources.list.d/${spec.repo.codename}.sources"
    ];
  };

  meta = {
    description = "Configure ${spec.repo.label} source and pin it to maximum APT priority";
    longDescription = ''
      Installs a deb822 APT source list and preferences pin giving
      ${spec.repo.label} priority 1001 so its packages are preferred.
    '';
    homepage = "https://github.com/aalx0451/nix-aalx-repo";
  };
}
