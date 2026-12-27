{
  lib,
  sources,
  mkPackage,
  hostPkgs,
  spec,
}:

mkPackage {
  inherit (sources.nuloader) pname src;
  version = "0+${builtins.substring 0 7 sources.nuloader.version}";
  revision = "1";
  dontConfigure = true;
  stripMachO = false;
  signMachO = false;

  nativeBuildInputs = [
    hostPkgs.plan9port
    hostPkgs.ldid
  ];

  buildPhase = ''
    runHook preBuild
    (cd nuxec && 9 mk CC="$CC" LDID="${lib.getExe hostPkgs.ldid}")
    (cd loader && 9 mk \
      CC="${lib.getExe hostPkgs.llvmPackages_22.clang-unwrapped}" \
      LD="${hostPkgs.llvmPackages_22.lld}/bin/ld.lld" \
      OBJCOPY="${hostPkgs.llvmPackages_22.llvm}/bin/llvm-objcopy")
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -d -m 0755 "$out/usr/local/bin"
    install -m 0755 nuxec/nuxec "$out/usr/local/bin/nuxec"
    install -d -m 0700 "$out/loader" "$out/boot"
    install -m 0600 loader/conf/loader.conf loader/conf/nuloader.conf "$out/loader/"
    install -m 0600 loader/nuloader.bin "$out/boot/nuloader.bin"
    runHook postInstall
  '';

  debian = {
    control = {
      Name = "nuloader";
      Section = "System";
      Priority = "optional";
      Author = spec.maintainer;
    };
    conffiles = [
      "/loader/loader.conf"
      "/loader/nuloader.conf"
    ];
    scripts.postinst = ''
      #!/bin/sh
      chmod 0700 /boot /loader >/dev/null 2>&1 || true
      chmod 0600 /boot/nuloader.bin /loader/loader.conf /loader/nuloader.conf >/dev/null 2>&1 || true
      exit 0
    '';
  };

  meta = {
    description = "Bootloader for the iPad 2,2";
    longDescription = ''
      nuloader is a bootloader for the iPad 2,2. It consists of a kexec
      utility named nuxec and a loader named nuloader.bin installed to /boot.
    '';
    homepage = "https://github.com/aalx0451/nuloader";
  };
}
