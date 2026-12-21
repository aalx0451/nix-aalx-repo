{
  sources,
  mkPackage,
  hostPkgs,
}:

mkPackage (finalAttrs: {
  inherit (sources.libgpg-error) pname version src;
  revision = "2";
  devPackageName = "libgpg-error-dev";
  buildSystem = "autotools";
  isLibrary = true;

  postPatch = ''
    ln -s lock-obj-pub.arm-apple-darwin.h src/syscfg/lock-obj-pub.darwin11.h
  '';

  env.CC_FOR_BUILD = "${hostPkgs.stdenv.cc}/bin/cc";

  configureFlags = [
    "--enable-install-gpg-error-config"
    "--disable-doc"
    "--disable-tests"
    "--disable-nls"
  ];

  debian.control = {
    Name = "libgpg-error";
    Section = "Security";
    Package = "libgpg-error0";
    Provides = [ "libgpg-error" ];
    Replaces = [ "libgpg-error" ];
  };

  meta = {
    description = "Common error values library for GnuPG components";
    longDescription = ''
      Shared error codes, helper functions, and portability primitives for all
      GnuPG libraries. Includes the gpg-error lookup utility.
    '';
    homepage = "https://www.gnupg.org/software/libgpg-error/";
  };
})
