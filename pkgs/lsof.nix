{
  sources,
  mkPackage,
  hostPkgs,
  fetchurl,
  runCommand,
}:

let
  osx108SdkTbz = fetchurl {
    url = "https://github.com/alexey-lysiuk/macos-sdk/releases/download/10.8/MacOSX10.8.tar.bz2";
    hash = "sha256-264qluFjgmhR96+M1KatUB+2FAEc33uAMEzV2oyEzXk=";
  };
  lsofHeaders = runCommand "lsof-osx108-headers" { } ''
    set -euo pipefail
    mkdir -p "$out/tmp"
    tar --warning=no-unknown-keyword -xjf "${osx108SdkTbz}" \
      -C "$out/tmp" \
      --strip-components=2 \
      MacOSX10.8.sdk/usr/include/net \
      MacOSX10.8.sdk/usr/include/netinet \
      MacOSX10.8.sdk/usr/include/rpc \
      MacOSX10.8.sdk/usr/include/libproc.h \
      MacOSX10.8.sdk/usr/include/sys/proc_info.h \
      MacOSX10.8.sdk/usr/include/sys/kern_control.h
    mv "$out/tmp/include/"* "$out/"
    rm -rf "$out/tmp"
  '';
in
mkPackage (finalAttrs: {
  inherit (sources.lsof) pname version src;
  revision = "2";
  buildSystem = "autotools";
  isLibrary = true;
  splitLib = true;
  libPackageName = "liblsof0";
  devPackageName = "liblsof-dev";
  libReplaces = [ "lsof (<< 4.99.7-2)" ];

  nativeBuildInputs = [
    hostPkgs.autoreconfHook
    hostPkgs.pkg-config
    hostPkgs.groff
  ];

  env.LSOF_HOST = "darwin";
  cppflags = [ "-I${lsofHeaders}" ];

  postPatch = ''
    substituteInPlace lib/dialects/darwin/dproc.c \
      --replace-fail 'case PROX_FDTYPE_NETPOLICY:' $'#ifdef PROX_FDTYPE_NETPOLICY\n        case PROX_FDTYPE_NETPOLICY:' \
      --replace-fail $'(void)process_netpolicy(ctx, pid, fdp->proc_fd);\n            break;' $'(void)process_netpolicy(ctx, pid, fdp->proc_fd);\n            break;\n#endif'
  '';

  configureFlags = [
    "--disable-security"
  ];

  debian.control = {
    Name = "lsof";
    Priority = "important";
    Section = "System";
  };

  meta = {
    description = "Utility to list open files";
    longDescription = ''
      Lists information about files, sockets, pipes, and directories opened by
      running processes using the Darwin libproc interface.
    '';
    homepage = "https://github.com/lsof-org/lsof";
  };
})
