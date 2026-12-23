{
  lib,
  sources,
  mkPackage,
  hostPkgs,
  fetchurl,
  runCommand,
  apt,
  ca-certificates,
  darwintools,
  debianutils,
  dpkg,
  libiconv,
  libressl,
  lz4,
  sed,
  shell-cmds,
  system-cmds,
  xxhash,
  zlib,
  zstd,
  spec,
}:

let
  version = "1.2.0";
  sdurlcache = fetchurl {
    url = "https://github.com/SaurikIT/SDURLCache/archive/6526bf5b976cf4f5898b6f0bdc7055bbfd700c57.tar.gz";
    hash = "sha256-3IF9icFSz2eZcHvMYAd7X3kNCRwbSK78GnJVj4+qD+k=";
  };
  # Reuse the same MacOSX 10.8 SDK archive as nix/sdk.nix for missing iOS 6 headers.
  osx108SdkTbz = fetchurl {
    url = "https://github.com/alexey-lysiuk/macos-sdk/releases/download/10.8/MacOSX10.8.tar.bz2";
    hash = "sha256-264qluFjgmhR96+M1KatUB+2FAEc33uAMEzV2oyEzXk=";
  };
  cydiaHeaders = runCommand "cydia-missing-headers" { } ''
    set -euo pipefail
    mkdir -p "$out/tmp" "$out/JavaScriptCore.framework" "$out/IOKit.framework" "$out/WebCore.framework/Headers" "$out/unicode" "$out/sys"
    tar --warning=no-unknown-keyword -xjf "${osx108SdkTbz}" \
      -C "$out/tmp" \
      --strip-components=1 \
      MacOSX10.8.sdk/System/Library/Frameworks/JavaScriptCore.framework/Versions/A/Headers \
      MacOSX10.8.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers
    mv "$out/tmp/System/Library/Frameworks/JavaScriptCore.framework/Versions/A/Headers" "$out/JavaScriptCore.framework/Headers"
    mv "$out/tmp/System/Library/Frameworks/IOKit.framework/Versions/A/Headers" "$out/IOKit.framework/Headers"
    cat > "$out/WebCore.framework/Headers/WebCoreThread.h" <<'EOF'
    #ifndef _WEBCORETHREAD_H_
    #define _WEBCORETHREAD_H_
    #ifdef __cplusplus
    extern "C" {
    #endif
    void WebThreadLock(void);
    void WebThreadUnlock(void);
    #ifdef __cplusplus
    }
    #endif
    #endif
    EOF
    cat > "$out/unicode/utrans.h" <<'EOF'
    #ifndef _CYDIA_UTRANS_H_
    #define _CYDIA_UTRANS_H_
    #include <unicode/utypes.h>
    #include <unicode/parseerr.h>
    #ifdef __cplusplus
    extern "C" {
    #endif
    typedef void *UTransliterator;
    typedef void UReplaceable;
    typedef enum UTransDirection {
      UTRANS_FORWARD = 0,
      UTRANS_REVERSE = 1
    } UTransDirection;
    typedef struct UReplaceableCallbacks {
      int32_t (*length)(const UReplaceable *rep);
      UChar (*charAt)(const UReplaceable *rep, int32_t offset);
      UChar32 (*char32At)(const UReplaceable *rep, int32_t offset);
      void (*replace)(UReplaceable *rep, int32_t start, int32_t limit, const UChar *text, int32_t textLength);
      void (*extract)(UReplaceable *rep, int32_t start, int32_t limit, UChar *dst);
      void (*copy)(UReplaceable *rep, int32_t start, int32_t limit, int32_t dest);
    } UReplaceableCallbacks;
    UTransliterator *utrans_openU(const UChar *id, int32_t idLength, UTransDirection dir, const UChar *rules, int32_t rulesLength, UParseError *parseError, UErrorCode *pErrorCode);
    void utrans_trans(const UTransliterator *trans, UReplaceable *rep, const UReplaceableCallbacks *repFunc, int32_t start, int32_t *limit, UErrorCode *status);
    #ifdef __cplusplus
    }
    #endif
    #endif
    EOF
    cat > "$out/sys/reboot.h" <<'EOF'
    #ifndef _SYS_REBOOT_H_
    #define _SYS_REBOOT_H_
    #define RB_AUTOBOOT  0
    #define RB_ASKNAME   0x01
    #define RB_SINGLE    0x02
    #define RB_NOSYNC    0x04
    #define RB_HALT      0x08
    #define RB_INITNAME  0x10
    #define RB_DFLTROOT  0x20
    #define RB_KDB       0x40
    #define RB_DUMP      0x80
    #define RB_POWEROFF  0x4000
    #define RB_QUICK     0x400
    #define RB_UPSDELAY  0x1000
    #ifdef __cplusplus
    extern "C" {
    #endif
    int reboot(int howto);
    #ifdef __cplusplus
    }
    #endif
    #endif
    EOF
    rm -rf "$out/tmp"
  '';
in
mkPackage (finalAttrs: {
  pname = "cydia";
  inherit version;
  revision = "2";
  inherit (sources.cydia) src;

  useLibcxx = true;
  dontConfigure = true;
  stripMachO = false;
  signMachO = false;

  postPatch = ''
    rm -rf SDURLCache
    mkdir -p SDURLCache
    tar -xzf "${sdurlcache}" --strip-components=1 -C SDURLCache
    substituteInPlace makefile \
      --replace-fail './uikit.sh' 'python3 uikit.sh' \
      --replace-fail 'flag := -I.' 'flag := -I. -I${cydiaHeaders}' \
      --replace-fail '-F$(SDK)/System/Library/PrivateFrameworks' '-F${cydiaHeaders} -F$(SDK)/System/Library/PrivateFrameworks'
  '';

  nativeBuildInputs = [
    hostPkgs.gnumake
    hostPkgs.ldid
    hostPkgs.python3
  ];

  targetDeps = [
    apt
    libiconv
    zlib
  ];

  runtimeDeps = [
    apt
    ca-certificates
    darwintools
    debianutils
    dpkg
    libressl
    lz4
    sed
    shell-cmds
    system-cmds
    xxhash
    zstd
  ];

  buildPhase = ''
    runHook preBuild
    export CYDIA_VERSION="${version}"
    printf '#define CYDIA_VERSION "%s"\n' "${version}" > Version.h
    make -j"$NIX_BUILD_CORES" all \
      ARCH="${spec.iosArch}" \
      IOS_MIN="${spec.iosMinVersion}" \
      SDK="$IOS_SDK_PATH" \
      SYSROOT="$IOS_SDK_PATH" \
      APT_PREFIX="${apt}${spec.defaultPrefix}" \
      CC="$CC" \
      CXX="$CXX" \
      AR="$AR" \
      STRIP="$STRIP" \
      LDID="${lib.getExe hostPkgs.ldid}"
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/var/lib/cydia" \
      "$out/etc/apt" \
      "$out/usr/libexec/cydia" \
      "$out/Library" \
      "$out/Applications"

    cp -a Trusted.gpg "$out/etc/apt/trusted.gpg.d"
    cp -a Sources.list "$out/etc/apt/sources.list.d"
    cp -a Library/* "$out/usr/libexec/cydia/"
    cp -a cfversion setnsfpn cydo "$out/usr/libexec/cydia/"
    cp -a LaunchDaemons "$out/Library/LaunchDaemons"

    cp -a MobileCydia.app "$out/Applications/Cydia.app"
    rm -rf "$out/Applications/Cydia.app/"*.lproj
    install -m 0755 MobileCydia "$out/Applications/Cydia.app/Cydia"
    ln -s Cydia "$out/Applications/Cydia.app/store"
    runHook postInstall
  '';

  debian = {
    control = {
      Name = "Cydia Installer";
      Priority = "required";
      Section = "Packaging";
      Author = "Jay Freeman (saurik) <saurik@saurik.com>";
      Depends = [
        "cydia-lproj (>= 1.1.10)"
        "uikittools (>= 1.1.4)"
      ];
      Provides = [
        "bigbossbetarepo"
        "cydia-sources"
      ];
      Replaces = [
        "bigboss"
        "bigbossbetarepo"
        "com.sosiphone.addcydia"
        "cydia-sources"
        "ispazio.net"
        "modmyifone"
        "saurik"
        "ste"
        "yellowsn0w.com"
        "zodttd"
      ];
      Conflicts = [
        "bigboss"
        "bigbossbetarepo"
        "com.sosiphone.addcydia"
        "cydia-sources"
        "ispazio.net"
        "modmyifone"
        "ste"
        "yellowsn0w.com"
        "zodttd"
      ];
      Tag = "purpose::uikit, cydia::essential, role::enduser";
    };
    scripts = {
      preinst = ''
        #!/bin/bash

        declare -a cydia
        cydia=($CYDIA)

        if [[ $1 == upgrade ]]; then
            if [[ ''${CYDIA+@} ]]; then
                if [[ ''${cydia[1]} -lt 1 ]]; then
                    echo 'PLEASE RESTART CYDIA!'
                    echo 'PLEASE RESTART CYDIA!'
                    echo 'PLEASE RESTART CYDIA!'
                else
                    eval "echo 'finish:reopen' >&''${cydia[0]}"
                fi
            fi
        fi

        exit 0
      '';
      postinst = ''
        #!/bin/sh
        chmod 6755 /usr/libexec/cydia/cydo
      '';
    };
  };

  meta = {
    description = "Graphical front-end for APT on iOS";
    longDescription = ''
      Graphical package manager for browsing, installing, and managing APT
      packages and repositories on iOS.
    '';
    homepage = "https://github.com/aalx0451/cydia";
  };
})
