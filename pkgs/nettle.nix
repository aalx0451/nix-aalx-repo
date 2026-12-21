{
  sources,
  mkPackage,
  hostPkgs,
  gmp,
}:

mkPackage (finalAttrs: {
  inherit (sources.nettle) pname version src;
  revision = "2";
  buildSystem = "autotools";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libnettle9";
  libProvides = [ "nettle-lib" ];
  libReplaces = [ "nettle-lib" ];

  nativeBuildInputs = [ hostPkgs.m4 ];
  targetDeps = [ gmp ];
  runtimeDeps = [ gmp ];

  env.CC_FOR_BUILD = "${hostPkgs.stdenv.cc}/bin/cc";

  configureFlags = [
    "--disable-assembler"
    "--disable-documentation"
    "--enable-public-key"
  ];

  debian.control = {
    Name = "GNU Nettle";
    Section = "Development";
  };

  meta = {
    description = "Low-level cryptographic library";
    longDescription = ''
      Low-level cryptographic library designed to fit easily into any context,
      used as the crypto backend for GnuTLS.
    '';
    homepage = "https://www.lysator.liu.se/~nisse/nettle/";
  };
})
