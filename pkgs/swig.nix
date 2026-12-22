{
  sources,
  mkPackage,
  zlib,
}:

mkPackage (finalAttrs: {
  inherit (sources.swig) pname version src;
  revision = "1";
  buildSystem = "autotools";
  useLibcxx = true;

  targetDeps = [ zlib ];

  configureFlags = [
    "--without-pcre"
  ];

  debian.control = {
    Name = "SWIG";
    Section = "Development";
  };

  meta = {
    description = "Simplified Wrapper and Interface Generator";
    longDescription = ''
      Connects C and C++ libraries with scripting languages by generating wrapper
      code from interface specifications.
    '';
    homepage = "https://www.swig.org/";
  };
})
