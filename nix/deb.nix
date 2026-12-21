{
  lib,
  pkgs,
  spec,
}:

{
  name ? "${control.Package}-${control.Version}-deb",
  root,
  control,
  scripts ? { },
  conffiles ? [ ],
  triggers ? "",
}:

let
  preferredOrder = [
    "Package"
    "Name"
    "Version"
    "Architecture"
    "Section"
    "Priority"
    "Essential"
    "Pre-Depends"
    "Depends"
    "Recommends"
    "Suggests"
    "Enhances"
    "Breaks"
    "Conflicts"
    "Replaces"
    "Provides"
    "Maintainer"
    "Installed-Size"
    "Homepage"
  ];

  isPresent =
    value:
    value != null
    && !(builtins.isList value && value == [ ])
    && !(builtins.isString value && value == "");

  formatFieldValue =
    value:
    if builtins.isList value then
      lib.concatStringsSep ", " (map toString value)
    else
      let
        rawLines = lib.splitString "\n" (lib.removeSuffix "\n" (toString value));
        first = builtins.head rawLines;
        rest = map (line: if line == "" then " ." else " ${line}") (builtins.tail rawLines);
      in
      lib.concatStringsSep "\n" ([ first ] ++ rest);

  renderControl =
    attrs:
    let
      enabled = lib.filterAttrs (_: isPresent) attrs;
      extraKeys = builtins.filter (k: !(builtins.elem k preferredOrder) && k != "Description") (
        builtins.attrNames enabled
      );
      orderedKeys =
        builtins.filter (k: builtins.hasAttr k enabled) preferredOrder
        ++ extraKeys
        ++ lib.optional (builtins.hasAttr "Description" enabled) "Description";
      lines = map (field: "${field}: ${formatFieldValue enabled.${field}}") orderedKeys;
    in
    lib.concatStringsSep "\n" lines + "\n";

  finalControl = {
    Architecture = spec.debianArch;
    Priority = "optional";
    Maintainer = spec.maintainer;
  }
  // control;

  controlFile = pkgs.writeText "${finalControl.Package}-control" (renderControl finalControl);
  debFileName = "${finalControl.Package}_${finalControl.Version}_${finalControl.Architecture}.deb";

  scriptFiles = lib.mapAttrs (
    scriptName: scriptText: pkgs.writeText "${finalControl.Package}-${scriptName}" scriptText
  ) scripts;

  scriptInstallCommands = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (scriptName: scriptPath: ''
      install -m 0755 "${scriptPath}" "pkg/DEBIAN/${scriptName}"
    '') scriptFiles
  );

  conffilesFile = pkgs.writeText "${finalControl.Package}-conffiles" (
    lib.concatStringsSep "\n" conffiles + "\n"
  );

  conffilesInstallCommand = lib.optionalString (conffiles != [ ]) ''
    install -m 0644 "${conffilesFile}" pkg/DEBIAN/conffiles
  '';

  triggersFile = pkgs.writeText "${finalControl.Package}-triggers" (
    lib.removeSuffix "\n" triggers + "\n"
  );

  triggersInstallCommand = lib.optionalString (triggers != "") ''
    install -m 0644 "${triggersFile}" pkg/DEBIAN/triggers
  '';
in
pkgs.runCommand name
  {
    nativeBuildInputs = [ pkgs.dpkg ];
    passthru = {
      inherit debFileName controlFile;
      control = finalControl;
    };
    meta = {
      description = "Debian package ${finalControl.Package} (${finalControl.Version}) for iOS 6 (${finalControl.Architecture})";
      platforms = lib.platforms.linux;
    };
  }
  ''
    mkdir -p pkg "$out"
    cp -a --reflink=auto "${root}/." pkg/
    chmod -R u+w pkg

    mkdir -p pkg/DEBIAN
    chmod 0755 pkg pkg/DEBIAN
    cp "${controlFile}" pkg/DEBIAN/control
    chmod 0644 pkg/DEBIAN/control

    if ! grep -q '^Installed-Size:' pkg/DEBIAN/control; then
      installedSize=$(du -sk --exclude=pkg/DEBIAN pkg | cut -f1)
      if grep -q '^Description:' pkg/DEBIAN/control; then
        sed -i "/^Description:/i Installed-Size: $installedSize" pkg/DEBIAN/control
      else
        printf 'Installed-Size: %s\n' "$installedSize" >> pkg/DEBIAN/control
      fi
    fi

    # Never ship the global Texinfo index directly; texinfo regenerates it via dpkg trigger.
    rm -f "pkg${spec.defaultPrefix}/share/info/dir"

    ${scriptInstallCommands}
    ${conffilesInstallCommand}
    ${triggersInstallCommand}

    dpkg-deb --root-owner-group --deb-format=2.0 --uniform-compression -Zgzip --build pkg "$out/${debFileName}"
  ''
