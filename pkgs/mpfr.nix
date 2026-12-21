{
  sources,
  mkPackage,
  gmp,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.mpfr) pname version src;
  revision = "2";
  devPackageName = "libmpfr-dev";
  buildSystem = "autotools";
  isLibrary = true;

  targetDeps = [ gmp ];
  runtimeDeps = [ gmp ];

  configureFlags = [
    "--with-gmp=${gmp}${spec.defaultPrefix}"
  ];

  debian.control = {
    Name = "GNU MPFR";
    Section = "Development";
    Package = "libmpfr6";
    Provides = [
      "libmpfr"
      "mpfr"
    ];
    Replaces = [
      "libmpfr"
      "mpfr"
    ];
  };

  meta = {
    description = "Multiple-precision floating-point computation library";
    longDescription = ''
      C library for multiple-precision binary floating-point computations with
      correct rounding, built on GNU MP.
    '';
    homepage = "https://www.mpfr.org/";
  };
})
