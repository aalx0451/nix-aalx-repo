{
  sources,
  mkPackage,
  hostPkgs,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.ninja) pname version src;
  revision = "1";
  useLibcxx = true;

  nativeBuildInputs = [ hostPkgs.ninja ];

  configurePhase = ''
    runHook preConfigure
    CFLAGS="$CXXFLAGS" python3 configure.py --platform=darwin
    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild
    ninja -j"$NIX_BUILD_CORES" ninja
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 ninja "$out${spec.defaultPrefix}/bin/ninja"
    runHook postInstall
  '';

  debian.control = {
    Name = "Ninja";
    Section = "Development";
  };

  meta = {
    description = "Small build system focused on speed";
    longDescription = ''
      Minimalist, fast build system designed to execute build graphs generated
      by higher-level tools such as CMake or Meson.
    '';
    homepage = "https://ninja-build.org/";
  };
})
