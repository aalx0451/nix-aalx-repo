{
  lib,
  sources,
  mkPackage,
  hostPkgs,
  spec,
}:

let
  binTools = [
    "LaunchApp"
    "setbright"
    "timetool"
    "uialert"
  ];
  sbinTools = [
    "lwvm"
    "mean"
    "mobile_install"
    "MobileActivationTool"
  ];
in
mkPackage (finalAttrs: {
  inherit (sources.debug-cmds) pname src;
  version = "29.1";
  revision = "1";
  dontConfigure = true;
  signMachO = false;
  stripMachO = false;

  postPatch = ''
    substituteInPlace shared/build.mk \
      --replace-fail 'LDFLAGS  ?= $(LIBS)' 'LDFLAGS  += $(LIBS)'
  '';

  buildPhase = ''
    runHook preBuild
    for d in ${lib.escapeShellArgs (binTools ++ sbinTools)}; do
      make -C "$d" -j"$NIX_BUILD_CORES" \
        VERBOSE=1 \
        SDK="$IOS_SDK_PATH" \
        CC="$CC" \
        LDID="${lib.getExe hostPkgs.ldid}" \
        CFLAGS="$CFLAGS $CPPFLAGS -std=gnu23" \
        OBJCFLAGS="$CFLAGS $CPPFLAGS -std=gnu23 -fobjc-arc"
    done
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p \
      "$out${spec.defaultPrefix}/bin" \
      "$out${spec.defaultPrefix}/sbin" \
      "$out${spec.defaultPrefix}/share/man/man1" \
      "$out${spec.defaultPrefix}/share/man/man8"

    for d in ${lib.escapeShellArgs binTools}; do
      install -m 0755 "$d/$d" "$out${spec.defaultPrefix}/bin/$d"
      install -m 0644 "$d/$d.1" "$out${spec.defaultPrefix}/share/man/man1/$d.1"
    done

    for d in ${lib.escapeShellArgs sbinTools}; do
      install -m 0755 "$d/$d" "$out${spec.defaultPrefix}/sbin/$d"
      install -m 0644 "$d/$d.8" "$out${spec.defaultPrefix}/share/man/man8/$d.8"
    done
    runHook postInstall
  '';

  debian.control = {
    Name = "Debug Commands";
    Section = "Utilities";
    Author = spec.maintainer;
  };

  meta = {
    description = "Reimplemented Apple internal iOS utilities";
    longDescription = ''
      Collection of reimplemented Apple internal command-line utilities for iOS:
      LaunchApp, MobileActivationTool, lwvm, mean, mobile_install, setbright,
      timetool, and uialert.
    '';
    homepage = "https://github.com/aalx0451/debug_cmds";
  };
})
