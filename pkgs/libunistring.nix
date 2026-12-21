{
  sources,
  mkPackage,
  libiconv,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.libunistring) pname version src;
  revision = "3";
  devPackageName = "libunistring-dev";
  buildSystem = "autotools";
  isLibrary = true;

  targetDeps = [ libiconv ];

  configureFlags = [
    "--with-libiconv-prefix=${libiconv}${spec.defaultPrefix}"
  ];

  debian.control = {
    Name = "GNU libunistring";
    Priority = "important";
    Section = "System";
    Package = "libunistring5";
    Provides = [ "libunistring" ];
    Replaces = [ "libunistring" ];
  };

  meta = {
    description = "Library for manipulating Unicode strings in C";
    longDescription = ''
      C library for Unicode string manipulation, normalization, casing, line
      breaking, and encoding conversion.
    '';
    homepage = "https://www.gnu.org/software/libunistring/";
  };
})
