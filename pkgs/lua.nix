{
  sources,
  mkPackage,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.lua) pname version src;
  revision = "1";
  isLibrary = true;

  cflags = [
    "-std=gnu99"
    "-DLUA_COMPAT_5_3"
  ];

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild
    make -C src -j"$NIX_BUILD_CORES" \
      CC="$CC" \
      AR="$AR rcu" \
      RANLIB="$RANLIB" \
      MYCFLAGS="$CFLAGS" \
      MYLDFLAGS="$LDFLAGS" \
      ios
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    make install \
      INSTALL_TOP="$out${spec.defaultPrefix}" \
      INSTALL_MAN="$out${spec.defaultPrefix}/share/man/man1"
    runHook postInstall
  '';

  debian.control = {
    Name = "Lua";
    Section = "Development";
  };

  meta = {
    description = "Lightweight embeddable scripting language";
    longDescription = ''
      Fast, lightweight, embeddable scripting language with a clean C API.
      Includes the lua interpreter and luac bytecode compiler.
    '';
    homepage = "https://www.lua.org/";
  };
})
