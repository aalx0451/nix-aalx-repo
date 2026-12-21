{ nix-llvm-ios6 }:

(import "${nix-llvm-ios6}/nix/spec.nix")
// {
  debianArch = "iphoneos-arm";
  defaultPrefix = "/usr";
  maintainer = "Polina Sireneva <aalx2176@gmail.com>";

  repo = {
    origin = "aalx0451's repo";
    label = "aalx0451's repo";
    suite = "stable";
    version = "1.4";
    codename = "aalx-repo";
    architectures = "iphoneos-arm";
    components = "main";
    description = "iOS 6 development tools";
  };
}
