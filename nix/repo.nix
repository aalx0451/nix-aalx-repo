{
  lib,
  pkgs,
  spec,
  debs,
  extraFiles ? { },
}:

let
  releaseConf = pkgs.writeText "apt-release.conf" ''
    APT::FTPArchive::Release {
      Origin "${spec.repo.origin}";
      Label "${spec.repo.label}";
      Suite "${spec.repo.suite}";
      Version "${spec.repo.version}";
      Codename "${spec.repo.codename}";
      Architectures "${spec.repo.architectures}";
      Components "${spec.repo.components}";
      Description "${spec.repo.description}";
    };
  '';

  copyDebs = lib.concatMapStringsSep "\n" (
    deb: "cp -a \"${deb}/${deb.debFileName}\" \"$out/debs/${deb.debFileName}\""
  ) debs;

  copyExtraFiles = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (relPath: src: ''
      mkdir -p "$out/$(dirname ${lib.escapeShellArg relPath})"
      cp -a "${src}" "$out/${relPath}"
    '') extraFiles
  );
in
pkgs.runCommand "aalx-apt-repo"
  {
    nativeBuildInputs = [
      pkgs.apt
      pkgs.bzip2
      pkgs.python3
    ];
    meta = {
      description = "APT repository for iOS 6 packages (${spec.repo.codename})";
      platforms = lib.platforms.linux;
    };
  }
  ''
    mkdir -p "$out/debs"
    ${copyDebs}
    ${copyExtraFiles}

    cd "$out"
    apt-ftparchive packages ./debs > Packages
    bzip2 -kf9 Packages
    apt-ftparchive -c "${releaseConf}" release . > "$TMPDIR/Release"
    mv "$TMPDIR/Release" Release
    python3 ${./index.py}
  ''
