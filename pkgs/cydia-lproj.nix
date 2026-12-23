{
  sources,
  mkPackage,
}:

mkPackage (finalAttrs: {
  pname = "cydia-lproj";
  version = "1.2.0";
  revision = "2";
  inherit (sources.cydia) src;

  dontConfigure = true;
  dontBuild = true;
  stripMachO = false;
  signMachO = false;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/Applications/Cydia.app"
    cp -a MobileCydia.app/*.lproj "$out/Applications/Cydia.app/"
    runHook postInstall
  '';

  debian.control = {
    Name = "Cydia Translations";
    Priority = "required";
    Section = "Packaging";
    Author = "Jay Freeman (saurik) <saurik@saurik.com>";
    Enhances = [ "cydia" ];
    Conflicts = [ "org.thebigboss.russiancydia" ];
    Provides = [ "org.thebigboss.russiancydia" ];
    Replaces = [
      "cydia"
      "org.thebigboss.russiancydia"
    ];
    Tag = "purpose::uikit, cydia::essential, role::enduser";
  };

  meta = {
    description = "Languages and translations for Cydia";
    longDescription = ''
      Localization resource bundles (.lproj) for the Cydia package manager UI.
    '';
    homepage = "https://github.com/aalx0451/cydia";
  };
})
