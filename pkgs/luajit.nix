{
  sources,
  mkPackage,
  hostPkgs,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.luajit) pname src;
  version = "2.1.1764341850";
  revision = "2";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libluajit-5.1-2";
  libProvides = [ "luajit-lib" ];
  libReplaces = [ "luajit-lib" ];

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild
    make -j"$NIX_BUILD_CORES" \
      PREFIX=${spec.defaultPrefix} \
      HOST_CC="${hostPkgs.pkgsi686Linux.stdenv.cc}/bin/gcc" \
      CROSS="${spec.cctoolsTarget}-" \
      STATIC_CC="$CC" \
      DYNAMIC_CC="$CC -fPIC" \
      TARGET_CC="$CC" \
      TARGET_LD="$CC" \
      TARGET_AR="$AR rcus" \
      TARGET_STRIP=true \
      TARGET_SYS=iOS \
      TARGET_FLAGS="$CFLAGS" \
      TARGET_LDFLAGS="$LDFLAGS" \
      XCFLAGS="-DLUAJIT_ENABLE_JIT" \
      amalg
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    make install \
      PREFIX=${spec.defaultPrefix} \
      DESTDIR="$out" \
      TARGET_SYS=iOS
    runHook postInstall
  '';

  postFixup = ''
    cat > "$TMPDIR/luajit-ent.plist" << 'EOF'
    <?xml version="1.0" encoding="UTF-8"?>
    <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
    <plist version="1.0">
    <dict>
      <key>dynamic-codesigning</key>
      <true/>
    </dict>
    </plist>
    EOF
    ${hostPkgs.ldid}/bin/ldid -S"$TMPDIR/luajit-ent.plist" "$out${spec.defaultPrefix}/bin/luajit"*
  '';

  debian.control = {
    Name = "LuaJIT";
    Section = "Development";
  };

  meta = {
    description = "Just-In-Time compiler for Lua";
    longDescription = ''
      Fast, Lua 5.1-compatible runtime featuring a tracing Just-In-Time (JIT)
      compiler and foreign function interface (FFI).
    '';
    homepage = "https://luajit.org/";
  };
})
