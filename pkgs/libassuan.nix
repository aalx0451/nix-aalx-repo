{
  sources,
  mkPackage,
  hostPkgs,
  libgpg-error,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.libassuan) pname version src;
  revision = "2";
  devPackageName = "libassuan-dev";
  buildSystem = "autotools";
  isLibrary = true;

  env.CC_FOR_BUILD = "${hostPkgs.stdenv.cc}/bin/cc";

  targetDeps = [ libgpg-error ];
  runtimeDeps = [ libgpg-error ];

  configureFlags = [
    "--with-libgpg-error-prefix=${libgpg-error}${spec.defaultPrefix}"
    "--disable-doc"
  ];

  debian.control = {
    Name = "libassuan";
    Section = "Security";
    Package = "libassuan9";
    Provides = [ "libassuan" ];
    Replaces = [ "libassuan" ];
  };

  meta = {
    description = "IPC library used by GnuPG components";
    longDescription = ''
      Small IPC library implementing the Assuan protocol used by GnuPG and its
      helper daemons such as gpg-agent and dirmngr.
    '';
    homepage = "https://www.gnupg.org/software/libassuan/";
  };
})
