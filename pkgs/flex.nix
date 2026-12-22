{
  sources,
  mkPackage,
  hostPkgs,
  m4,
}:

mkPackage (finalAttrs: {
  inherit (sources.flex) pname version src;
  revision = "2";
  buildSystem = "autotools";

  nativeBuildInputs = [ hostPkgs.m4 ];
  env.CC_FOR_BUILD = "${hostPkgs.stdenv.cc}/bin/cc -std=gnu11";
  runtimeDeps = [ m4 ];

  configureFlags = [
    "ac_cv_func_malloc_0_nonnull=yes"
    "ac_cv_func_realloc_0_nonnull=yes"
  ];

  debian.control = {
    Name = "Flex";
    Priority = "standard";
    Section = "Development";
  };

  meta = {
    description = "Fast lexical analyzer generator";
    longDescription = ''
      Tool for generating C/C++ lexical analyzers (scanners) from pattern rules
      and associated actions.
    '';
    homepage = "https://github.com/westes/flex";
  };
})
