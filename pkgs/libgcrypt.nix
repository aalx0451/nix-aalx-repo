{
  sources,
  mkPackage,
  hostPkgs,
  libgpg-error,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.libgcrypt) pname version src;
  revision = "3";
  devPackageName = "libgcrypt-dev";
  buildSystem = "autotools";
  isLibrary = true;

  postPatch = ''
    substituteInPlace tests/bench-slope.c \
      --replace-fail '#include <stdlib.h>' $'#include <stdlib.h>\n#include <sys/time.h>'
  '';

  env.CC_FOR_BUILD = "${hostPkgs.stdenv.cc}/bin/cc";

  targetDeps = [ libgpg-error ];
  runtimeDeps = [ libgpg-error ];

  configureFlags = [
    "--disable-asm"
    "--disable-doc"
    "--with-libgpg-error-prefix=${libgpg-error}${spec.defaultPrefix}"
  ];

  debian.control = {
    Name = "Libgcrypt";
    Section = "Security";
    Package = "libgcrypt20";
    Provides = [
      "libgcrypt"
      "gcrypt"
    ];
    Replaces = [
      "libgcrypt"
      "gcrypt"
    ];
  };

  meta = {
    description = "General-purpose cryptographic library based on GnuPG";
    longDescription = ''
      Cryptographic library providing symmetric ciphers, hashes, MACs, and public
      key primitives for GnuPG. Includes dumpsexp, hmac256, and mpicalc.
    '';
    homepage = "https://www.gnupg.org/software/libgcrypt/";
  };
})
