{
  lib,
  sources,
  mkPackage,
}:

mkPackage (finalAttrs: {
  inherit (sources.json-c) pname src;
  version = lib.head (lib.splitString "-" sources.json-c.version);
  revision = "2";
  devPackageName = "libjson-c-dev";
  buildSystem = "cmake";
  isLibrary = true;

  cmakeFlags = [
    "-DBUILD_TESTING=OFF"
    "-DBUILD_SHARED_LIBS=ON"
    "-DCMAKE_POLICY_VERSION_MINIMUM=3.5"
  ];

  debian.control = {
    Name = "json-c";
    Priority = "important";
    Section = "Development";
    Package = "libjson-c5";
    Provides = [
      "libjson-c"
      "json-c"
    ];
    Replaces = [
      "libjson-c"
      "json-c"
    ];
  };

  meta = {
    description = "JSON implementation in C";
    longDescription = ''
      Lightweight reference-counted C library for parsing, constructing, and
      serializing JSON data, used by APT.
    '';
    homepage = "https://github.com/json-c/json-c";
  };
})
