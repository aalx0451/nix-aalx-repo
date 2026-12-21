{
  lib,
  pkgs,
  baseSdk,
}:

let
  # Reuse the same MacOSX 10.8 SDK archive as nix-llvm-ios6 so the store copy is shared.
  osx108SdkTbz = pkgs.fetchurl {
    url = "https://github.com/alexey-lysiuk/macos-sdk/releases/download/10.8/MacOSX10.8.tar.bz2";
    hash = "sha256-264qluFjgmhR96+M1KatUB+2FAEc33uAMEzV2oyEzXk=";
  };

  osxExtrasList = [
    "usr/include/ar.h"
    "usr/include/arpa/ftp.h"
    "usr/include/arpa/telnet.h"
    "usr/include/crt_externs.h"
    "usr/include/libc.h"
    "usr/include/libproc.h"
    "usr/include/nlist.h"
    "usr/include/utmp.h"
    "usr/include/sys/proc_info.h"
    "usr/include/sys/kern_control.h"
    "usr/include/net/route.h"
    "System/Library/Frameworks/CoreServices.framework"
  ];

  osxExtras = pkgs.runCommand "ios6-sdk-osx108-extras" { } ''
    set -euo pipefail
    mkdir -p "$out"
    tar --warning=no-unknown-keyword -xjf "${osx108SdkTbz}" \
      -C "$out" \
      --strip-components=1 \
      ${lib.escapeShellArgs (map (p: "MacOSX10.8.sdk/${p}") osxExtrasList)}
  '';

  # Helper shell functions for symlink-copying an SDK tree and materializing only touched dirs.
  sdkHelpers = ''
    materialize_dir() {
      local root="$1"
      local src_root="$2"
      local rel="$3"
      if [ "$rel" = "." ] || [ -z "$rel" ]; then
        return
      fi
      local cur="$root"
      local src="$src_root"
      local IFS="/"
      for part in $rel; do
        cur="$cur/$part"
        src="$src/$part"
        if [ -L "$cur" ]; then
          rm "$cur"
          mkdir -p "$cur"
          for child in "$src"/*; do
            ln -s "$child" "$cur/$(basename "$child")"
          done
        elif [ ! -d "$cur" ]; then
          mkdir -p "$cur"
        fi
      done
    }

    symlink_root() {
      local dst="$1"
      local src="$2"
      mkdir -p "$dst"
      for entry in "$src"/*; do
        ln -s "$entry" "$dst/$(basename "$entry")"
      done
    }
  '';

  sdkRoot = pkgs.runCommand "iphoneos6.1-sdk-patched" { } ''
    set -euo pipefail
    ${sdkHelpers}
    symlink_root "$out" "${baseSdk}"

    for rel in ${lib.escapeShellArgs osxExtrasList}; do
      src="${osxExtras}/$rel"
      dst="$out/$rel"
      if [ -e "$dst" ] || [ -L "$dst" ]; then
        continue
      fi
      materialize_dir "$out" "${baseSdk}" "$(dirname "$rel")"
      ln -s "$src" "$dst"
    done
  '';

  mkSdk =
    {
      name ? "ios6-sdk-masked",
      sharedCacheDeps ? [ ],
    }:
    if sharedCacheDeps == [ ] then
      sdkRoot
    else
      let
        maskDepCommands = lib.concatMapStringsSep "\n" (
          dep:
          if dep.sharedCacheLibs != [ ] then
            lib.concatMapStringsSep "\n" (pat: "mask_lib ${lib.escapeShellArg pat}") dep.sharedCacheLibs
          else
            ''
              shopt -s nullglob
              for afile in "${dep.outPath}${dep.prefix}/lib"/lib*.a; do
                mask_lib "$(basename "$afile" .a)"
              done
              shopt -u nullglob
            ''
        ) sharedCacheDeps;
      in
      pkgs.runCommand name { } ''
        set -euo pipefail
        ${sdkHelpers}
        symlink_root "$out" "${sdkRoot}"
        materialize_dir "$out" "${sdkRoot}" "usr/lib"

        mask_lib() {
          local pattern="$1"
          local matches=()
          if [[ "$pattern" == */* ]]; then
            materialize_dir "$out" "${sdkRoot}" "$(dirname "$pattern")"
            shopt -s nullglob
            matches=("$out"/$pattern)
            shopt -u nullglob
            for m in "''${matches[@]}"; do
              echo "masking SDK entry: ''${m#$out/}"
              rm -rf "$m"
            done
          elif [[ "$pattern" == *\** ]]; then
            shopt -s nullglob
            matches=("$out/usr/lib"/$pattern)
            shopt -u nullglob
            for m in "''${matches[@]}"; do
              echo "masking SDK entry: ''${m#$out/}"
              rm -f "$m"
            done
          else
            shopt -s nullglob
            matches=(
              "$out/usr/lib/$pattern.dylib"
              "$out/usr/lib/$pattern".*.dylib
              "$out/usr/lib/$pattern.tbd"
              "$out/usr/lib/$pattern".*.tbd
            )
            shopt -u nullglob
            for m in "''${matches[@]}"; do
              echo "masking SDK entry: ''${m#$out/}"
              rm -f "$m"
            done
          fi
        }

        ${maskDepCommands}
      '';
in
{
  inherit
    osxExtras
    sdkRoot
    mkSdk
    ;
}
