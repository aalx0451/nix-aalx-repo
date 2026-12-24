{
  sources,
  mkPackage,
  zlib,
  zstd,
  lz4,
  xxhash,
  libressl,
  libiconv,
}:

mkPackage (finalAttrs: {
  inherit (sources.rsync) pname version src;
  revision = "1";
  buildSystem = "autotools";

  postPatch = ''
    echo '#ifndef AT_REMOVEDIR' >> rsync.h
    echo '#define AT_REMOVEDIR 0x0080' >> rsync.h
    echo '#endif' >> rsync.h
  '';

  targetDeps = [
    zlib
    zstd
    lz4
    xxhash
    libressl
    libiconv
  ];
  runtimeDeps = [
    zstd
    lz4
    xxhash
    libressl
  ];

  configureFlags = [
    "--disable-md2man"
    "--disable-acl-support"
    "--disable-xattr-support"
    "--disable-simd"
    "--disable-asm"
    "--disable-idn"
    "--enable-zstd"
    "--enable-lz4"
    "--enable-xxhash"
    "--enable-openssl"
  ];

  debian.control = {
    Name = "rsync";
    Priority = "standard";
    Section = "Networking";
  };

  meta = {
    description = "Fast remote and local file-copying tool";
    longDescription = ''
      Synchronizes files and directory trees locally or over SSH using a
      delta-transfer algorithm with optional zstd, lz4, and xxhash support.
    '';
    homepage = "https://rsync.samba.org/";
  };
})
