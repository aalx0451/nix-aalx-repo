{
  sources,
  mkPackage,
  hostPkgs,
}:

mkPackage (finalAttrs: {
  inherit (sources.dash) pname version src;
  revision = "1";
  buildSystem = "autotools";

  env.CC_FOR_BUILD = "${hostPkgs.stdenv.cc}/bin/cc";

  debian.control = {
    Name = "Dash";
    Priority = "standard";
    Section = "Terminal_Support";
  };

  meta = {
    description = "POSIX-compliant Almquist shell";
    longDescription = ''
      Minimal, fast POSIX-compliant shell derived from the NetBSD Almquist shell
      (ash), suited for running system and build scripts with low overhead.
    '';
    homepage = "http://gondor.apana.org.au/~herbert/dash/";
  };
})
