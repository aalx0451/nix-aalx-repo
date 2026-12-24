{
  sources,
  mkPackage,
  fetchurl,
  runCommand,
  spec,
}:

let
  xnuTgz = fetchurl {
    url = "https://github.com/apple-oss-distributions/xnu/archive/refs/tags/xnu-2050.22.13.tar.gz";
    hash = "sha256-xH0yKfGTeacCn3Q65V3W1qtGKET0g7+dzN7D0B9TJq0=";
  };
  netHeaders = runCommand "network-cmds-xnu-headers" { } ''
    set -euo pipefail
    mkdir -p "$out/tmp"
    tar -xzf "${xnuTgz}" \
      -C "$out/tmp" \
      --strip-components=2 \
      xnu-xnu-2050.22.13/bsd/net \
      xnu-xnu-2050.22.13/bsd/netinet \
      xnu-xnu-2050.22.13/bsd/netinet6 \
      xnu-xnu-2050.22.13/bsd/netkey \
      xnu-xnu-2050.22.13/bsd/sys/ev.h \
      xnu-xnu-2050.22.13/bsd/sys/kern_event.h \
      xnu-xnu-2050.22.13/bsd/sys/kern_control.h \
      xnu-xnu-2050.22.13/bsd/sys/sys_domain.h \
      xnu-xnu-2050.22.13/bsd/sys/socket.h \
      xnu-xnu-2050.22.13/bsd/sys/sockio.h \
      xnu-xnu-2050.22.13/bsd/sys/socketvar.h \
      xnu-xnu-2050.22.13/bsd/sys/mbuf.h \
      xnu-xnu-2050.22.13/bsd/sys/domain.h \
      xnu-xnu-2050.22.13/bsd/sys/protosw.h \
      xnu-xnu-2050.22.13/bsd/sys/unpcb.h
    find "$out/tmp" -type f ! -name '*.h' -delete
    mv "$out/tmp/"* "$out/"
    rm -rf "$out/tmp"
  '';
in
mkPackage (finalAttrs: {
  inherit (sources.network-cmds) pname version src;
  revision = "1";
  dontConfigure = true;

  cppflags = [ "-I${netHeaders}" ];

  buildPhase = ''
    runHook preBuild
    mkdir -p build
    failed=""

    build_tproj() {
      local dir="$1"
      local outname="$2"
      shift 2
      echo "Building $outname..."
      if ! $CC $CFLAGS $CPPFLAGS -D'__FBSDID(x)=' -DINET6 -DPRIVATE -D__APPLE_API_PRIVATE -D__APPLE_USE_RFC_2292 -DTARGET_OS_EMBEDDED=1 -I"$dir" "$@" -o "build/$outname" $LDFLAGS; then
        echo "FAILED_TPROJ: $outname" >&2
        failed="$failed $outname"
      fi
    }

    build_tproj arp.tproj arp arp.tproj/arp.c
    build_tproj ifconfig.tproj ifconfig ifconfig.tproj/*.c
    build_tproj ip6addrctl.tproj ip6addrctl ip6addrctl.tproj/ip6addrctl.c
    build_tproj ndp.tproj ndp ndp.tproj/ndp.c
    build_tproj netstat.tproj netstat netstat.tproj/*.c
    build_tproj ping.tproj ping ping.tproj/ping.c
    build_tproj ping6.tproj ping6 ping6.tproj/*.c
    build_tproj route.tproj route route.tproj/route.c
    build_tproj traceroute.tproj traceroute traceroute.tproj/*.c
    build_tproj traceroute6.tproj traceroute6 traceroute6.tproj/traceroute6.c

    if [ -n "$failed" ]; then
      echo "Failed tprojs:$failed" >&2
      exit 1
    fi
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/sbin" \
      "$out${spec.defaultPrefix}/bin" \
      "$out${spec.defaultPrefix}/sbin" \
      "$out${spec.defaultPrefix}/share/man/man1" \
      "$out${spec.defaultPrefix}/share/man/man8"

    install -m 0755 build/ifconfig build/ping build/ping6 build/route "$out/sbin/"
    install -m 0755 build/netstat build/traceroute build/traceroute6 "$out${spec.defaultPrefix}/bin/"
    install -m 0755 build/arp build/ip6addrctl build/ndp "$out${spec.defaultPrefix}/sbin/"

    for d in arp.tproj ifconfig.tproj ip6addrctl.tproj ndp.tproj netstat.tproj ping.tproj ping6.tproj route.tproj traceroute.tproj traceroute6.tproj; do
      for m in "$d"/*.1; do [ -f "$m" ] && install -m 0644 "$m" "$out${spec.defaultPrefix}/share/man/man1/"; done
      for m in "$d"/*.8; do [ -f "$m" ] && install -m 0644 "$m" "$out${spec.defaultPrefix}/share/man/man8/"; done
    done
    runHook postInstall
  '';

  debian.control = {
    Name = "Network Commands";
    Priority = "important";
    Section = "Networking";
  };

  meta = {
    description = "Apple network tools (ifconfig, netstat, ping, route, traceroute)";
    longDescription = ''
      Selected utilities from Apple's network_cmds distribution: arp, ifconfig,
      ip6addrctl, ndp, netstat, ping, ping6, route, traceroute, and traceroute6.
    '';
    homepage = "https://github.com/apple-oss-distributions/network_cmds";
  };
})
