{
  sources,
  mkPackage,
  hostPkgs,
  libgpg-error,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.libksba) pname version src;
  revision = "2";
  devPackageName = "libksba-dev";
  buildSystem = "autotools";
  isLibrary = true;

  env.CC_FOR_BUILD = "${hostPkgs.stdenv.cc}/bin/cc";

  targetDeps = [ libgpg-error ];
  runtimeDeps = [ libgpg-error ];

  configureFlags = [
    "--with-libgpg-error-prefix=${libgpg-error}${spec.defaultPrefix}"
  ];

  debian.control = {
    Name = "libksba";
    Section = "Security";
    Package = "libksba8";
    Provides = [ "libksba" ];
    Replaces = [ "libksba" ];
  };

  meta = {
    description = "X.509 and CMS library for GnuPG";
    longDescription = ''
      Library making X.509 certificates, CRLs, and CMS cryptographic messages
      accessible to GnuPG and gpgsm.
    '';
    homepage = "https://www.gnupg.org/software/libksba/";
  };
})
