{
  lib,
  pkgs,
  spec,
  sdk,
  toolchain,
  mkPackage,
}:

let
  pkgFiles = lib.filterAttrs (
    name: type: type == "regular" && lib.hasSuffix ".nix" name && !(lib.hasPrefix "_" name)
  ) (builtins.readDir ../pkgs);

  sources = import ../_sources/generated.nix {
    inherit (pkgs)
      fetchgit
      fetchurl
      fetchFromGitHub
      dockerTools
      ;
  };
in
lib.makeScope pkgs.newScope (
  self:
  {
    inherit
      spec
      sdk
      toolchain
      mkPackage
      sources
      ;

    hostPkgs = pkgs;
  }
  // lib.mapAttrs' (
    file: _:
    lib.nameValuePair (lib.removeSuffix ".nix" file) (self.callPackage (../pkgs + "/${file}") { })
  ) pkgFiles
)
