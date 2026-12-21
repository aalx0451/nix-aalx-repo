{
  sources,
  mkPackage,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.tree) pname version src;
  revision = "1";

  cflags = [
    "-std=c11"
  ];
  cppflags = [
    "-DLARGEFILE_SOURCE"
    "-D_FILE_OFFSET_BITS=64"
  ];

  buildPhase = ''
    runHook preBuild
    make -j"$NIX_BUILD_CORES" \
      CC="$CC" \
      CFLAGS="$CFLAGS" \
      CPPFLAGS="$CPPFLAGS" \
      LDFLAGS="$LDFLAGS" \
      tree
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 tree "$out${spec.defaultPrefix}/bin/tree"
    runHook postInstall
  '';

  debian.control = {
    Name = "tree";
    Section = "Utilities";
  };

  meta = {
    description = "Recursive directory listing utility";
    longDescription = ''
      Displays directory contents recursively as an indented, optionally colored
      tree listing.
    '';
    homepage = "https://gitlab.com/OldManProgrammer/unix-tree";
  };
})
