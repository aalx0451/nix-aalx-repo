{
  sources,
  mkPackage,
  hostPkgs,
}:

mkPackage (finalAttrs: {
  inherit (sources.libplist) pname version src;
  revision = "2";
  devPackageName = "libplist-dev";
  buildSystem = "autotools";
  isLibrary = true;
  useLibcxx = true;

  nativeBuildInputs = [ hostPkgs.pkg-config ];

  configureFlags = [
    "--without-cython"
  ];

  debian.control = {
    Name = "libplist";
    Section = "Development";
    Package = "libplist-2.0-12";
    Provides = [ "libplist" ];
    Replaces = [ "libplist" ];
  };

  meta = {
    description = "Library for handling Apple binary and XML property lists";
    longDescription = ''
      Small portable C library for reading and writing Apple binary and XML
      property lists (.plist). Includes the plistutil converter.
    '';
    homepage = "https://libimobiledevice.org/";
  };
})
