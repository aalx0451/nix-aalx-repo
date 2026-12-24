{
  sources,
  mkPackage,
  hostPkgs,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.libevent) pname version src;
  revision = "1";
  buildSystem = "autotools";
  isLibrary = true;
  devPackageName = "libevent-dev";

  nativeBuildInputs = [ hostPkgs.pkg-config ];

  configureFlags = [
    "--disable-samples"
    "--disable-regress"
    "--disable-libevent-regress"
    "--disable-openssl"
    "--enable-shared"
    "--enable-static"
  ];

  postPatch = ''
    substituteInPlace Makefile.in \
      --replace-quiet '$(MAYBE_CORE)' 'libevent_core.la'
    substituteInPlace Makefile.in \
      --replace-fail 'libevent_pthreads_la_LIBADD = ' 'libevent_pthreads_la_LIBADD = libevent_core.la ' \
      --replace-fail 'libevent_openssl_la_LIBADD = ' 'libevent_openssl_la_LIBADD = libevent_core.la '
  '';

  debian.control = {
    Package = "libevent-2.1-7";
    Name = "libevent";
    Section = "Libraries";
    Provides = [ "libevent" ];
    Replaces = [ "libevent" ];
  };

  meta = {
    description = "Asynchronous event notification library";
    longDescription = ''
      Provides a mechanism to execute callback functions when a specific event
      occurs on a file descriptor or after a timeout has been reached.
    '';
    homepage = "https://libevent.org/";
  };
})
