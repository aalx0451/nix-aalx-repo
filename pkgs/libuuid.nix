{
  sources,
  mkPackage,
}:

mkPackage (finalAttrs: {
  inherit (sources.libuuid) pname version src;
  revision = "2";
  devPackageName = "libuuid-dev";
  buildSystem = "autotools";
  isLibrary = true;

  postPatch = ''
    substituteInPlace libuuid/src/uuid_time.c \
      --replace-fail \
        'extern time_t uuid_time(const uuid_t uu, struct timeval *ret_tv) __attribute__((weak, alias("__uuid_time")));' \
        'time_t uuid_time(const uuid_t uu, struct timeval *ret_tv) { return __uuid_time(uu, ret_tv); }'
  '';

  configureFlags = [
    "--disable-all-programs"
    "--enable-libuuid"
    "--disable-nls"
    "--disable-year2038"
  ];

  debian.control = {
    Name = "libuuid";
    Section = "Development";
    Package = "libuuid1";
    Provides = [
      "libuuid"
      "uuid"
    ];
    Replaces = [
      "libuuid"
      "uuid"
    ];
  };

  meta = {
    description = "Universally Unique Identifier (UUID) library";
    longDescription = ''
      Portable library from util-linux for generating, parsing, and comparing
      RFC 4122 universally unique identifiers.
    '';
    homepage = "https://www.kernel.org/pub/linux/utils/util-linux/";
  };
})
