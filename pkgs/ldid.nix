{
  sources,
  mkPackage,
  libplist,
  libressl,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.ldid) pname version src;
  revision = "1";
  buildSystem = "make";
  useLibcxx = true;

  targetDeps = [
    libplist
    libressl
  ];
  runtimeDeps = [
    libplist
    libressl
  ];

  ldflags = [
    "-lplist-2.0"
    "-lcrypto"
  ];

  makeFlags = [
    "PREFIX=${spec.defaultPrefix}"
    "VERSION=${sources.ldid.version}"
    "LIBPLIST_INCLUDES=-I${libplist}${spec.defaultPrefix}/include"
    "LIBPLIST_LIBS=-L${libplist}${spec.defaultPrefix}/lib -lplist-2.0"
    "LIBCRYPTO_INCLUDES=-I${libressl}${spec.defaultPrefix}/include"
    "LIBCRYPTO_LIBS=-L${libressl}${spec.defaultPrefix}/lib -lcrypto"
  ];

  installFlags = [
    "DESTDIR=${placeholder "out"}"
  ];

  debian.control = {
    Name = "Link Identity Editor";
    Version = "1:${sources.ldid.version}-1";
    Priority = "required";
    Section = "Development";
  };

  meta = {
    description = "Pseudo-codesign and manage entitlements in Mach-O binaries";
    longDescription = ''
      Saurik/Procursus tool for inspecting and applying ad-hoc code signatures
      and XML entitlements to Mach-O binaries on iOS.
    '';
    homepage = "https://github.com/ProcursusTeam/ldid";
  };
})
