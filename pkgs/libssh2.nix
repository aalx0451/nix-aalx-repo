{
  sources,
  mkPackage,
  libressl,
  zlib,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.libssh2) pname version src;
  revision = "2";
  devPackageName = "libssh2-dev";
  buildSystem = "autotools";
  isLibrary = true;

  targetDeps = [
    libressl
    zlib
  ];
  runtimeDeps = [
    libressl
  ];

  configureFlags = [
    "--with-crypto=openssl"
    "--with-libssl-prefix=${libressl}${spec.defaultPrefix}"
    "--with-libz-prefix=${zlib}${spec.defaultPrefix}"
    "--disable-examples-build"
  ];

  debian.control = {
    Name = "libssh2";
    Section = "Development";
    Package = "libssh2-1";
    Provides = [ "libssh2" ];
    Replaces = [ "libssh2" ];
  };

  meta = {
    description = "Client-side C library implementing the SSH2 protocol";
    longDescription = ''
      Client-side C library implementing SSH2 transport, authentication, channels,
      SCP, and SFTP for curl and libgit2-style tools.
    '';
    homepage = "https://libssh2.org/";
  };
})
