{
  sources,
  mkPackage,
  spec,
}:

let
  bins = [
    "killall"
    "renice"
    "script"
    "time"
    "which"
  ];
in
mkPackage (finalAttrs: {
  inherit (sources.shell-cmds) pname version src;
  revision = "8";
  dontConfigure = true;

  postPatch = ''
    substituteInPlace killall/killall.c \
      --replace-fail '#include <sys/user.h>' '/* ios6: no sys/user.h */'
  '';

  buildPhase = ''
    runHook preBuild
    mkdir -p build
    for bin in ${toString bins}; do
      echo "Building $bin..."
      $CC $CFLAGS -D'__FBSDID(x)=' -DHAVE_UTMPX=1 -I"$bin" -o "build/$bin" "$bin"/*.c $LDFLAGS
    done
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out${spec.defaultPrefix}/bin" "$out${spec.defaultPrefix}/share/man/man1" "$out${spec.defaultPrefix}/share/man/man8"
    for bin in ${toString bins}; do
      install -m 0755 "build/$bin" "$out${spec.defaultPrefix}/bin/$bin"
      if [ -f "$bin/$bin.1" ]; then
        install -m 0644 "$bin/$bin.1" "$out${spec.defaultPrefix}/share/man/man1/"
      fi
      if [ -f "$bin/$bin.8" ]; then
        install -m 0644 "$bin/$bin.8" "$out${spec.defaultPrefix}/share/man/man8/"
      fi
    done
    runHook postInstall
  '';

  debian.control = {
    Name = "Shell Commands";
    Priority = "required";
    Section = "Utilities";
  };

  meta = {
    description = "Apple shell utilities (killall, renice, script, time, which)";
    longDescription = ''
      Selected utilities from Apple's shell_cmds distribution: killall, renice,
      script, time, and which.
    '';
    homepage = "https://github.com/apple-oss-distributions/shell_cmds";
  };
})
