{
  sources,
  mkPackage,
  gmp,
  mpfr,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.mpc) pname version src;
  revision = "2";
  devPackageName = "libmpc-dev";
  buildSystem = "autotools";
  isLibrary = true;

  targetDeps = [
    gmp
    mpfr
  ];
  runtimeDeps = [
    gmp
    mpfr
  ];

  configureFlags = [
    "--with-gmp=${gmp}${spec.defaultPrefix}"
    "--with-mpfr=${mpfr}${spec.defaultPrefix}"
  ];

  debian.control = {
    Name = "GNU MPC";
    Section = "Development";
    Package = "libmpc3";
    Provides = [
      "libmpc"
      "mpc"
    ];
    Replaces = [
      "libmpc"
      "mpc"
    ];
  };

  meta = {
    description = "Multiple-precision complex arithmetic library";
    longDescription = ''
      C library for complex floating-point arithmetic with exact rounding, built
      on top of GNU MP and MPFR.
    '';
    homepage = "https://www.gnu.org/software/mpc/";
  };
})
