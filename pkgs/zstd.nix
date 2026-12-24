{
  sources,
  mkPackage,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.zstd) pname version src;
  revision = "2";
  buildSystem = "cmake";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libzstd1";
  libPriority = "important";
  libProvides = [ "zstd-lib" ];
  libReplaces = [ "zstd-lib" ];

  cmakeFlags = [
    "-S"
    "build/cmake"
    "-DZSTD_BUILD_PROGRAMS=ON"
    "-DZSTD_BUILD_SHARED=ON"
    "-DZSTD_BUILD_STATIC=ON"
    "-DZSTD_BUILD_TESTS=OFF"
    "-DZSTD_BUILD_CONTRIB=OFF"
    "-DZSTD_MULTITHREAD_SUPPORT=ON"
  ];

  debian.control = {
    Name = "Zstandard";
    Section = "Archiving";
  };

  meta = {
    description = "Fast lossless compression command-line tool";
    longDescription = ''
      Provides the zstd, unzstd, and zstdcat tools offering high compression
      ratios at fast speeds. The shared library lives in libzstd1.
    '';
    homepage = "https://facebook.github.io/zstd/";
  };
})
