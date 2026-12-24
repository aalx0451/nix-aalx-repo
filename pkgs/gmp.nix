{
  sources,
  mkPackage,
  hostPkgs,
}:

mkPackage (finalAttrs: {
  inherit (sources.gmp) pname version src;
  revision = "2";
  devPackageName = "libgmp-dev";
  buildSystem = "autotools";
  isLibrary = true;

  nativeBuildInputs = [ hostPkgs.m4 ];
  env.CC_FOR_BUILD = "${hostPkgs.stdenv.cc}/bin/cc";

  configureFlags = [
    "--disable-assembly"
    "--enable-static"
    "--enable-shared"
  ];

  debian.control = {
    Name = "GNU MP";
    Priority = "required";
    Section = "Development";
    Package = "libgmp10";
    Provides = [
      "libgmp"
      "gmp"
    ];
    Replaces = [
      "libgmp"
      "gmp"
    ];
  };

  meta = {
    description = "Arbitrary-precision arithmetic library";
    longDescription = ''
      GNU Multiple Precision Arithmetic Library for fast arbitrary-precision
      integer, rational, and floating-point arithmetic.
    '';
    homepage = "https://gmplib.org/";
  };
})
