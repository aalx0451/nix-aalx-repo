{
  sources,
  mkPackage,
  hostPkgs,
  fetchurl,
  writeTextDir,
  symlinkJoin,
  perl,
  spec,
}:

let
  collateH = fetchurl {
    url = "https://raw.githubusercontent.com/apple-oss-distributions/Libc/Libc-825.24/locale/FreeBSD/collate.h";
    hash = "sha256-DIODi35zRA9Eq7AVCJFEzK4V1OFylukaU0FnPmo+gkk=";
  };

  msgcatH = fetchurl {
    url = "https://raw.githubusercontent.com/apple-oss-distributions/Libc/Libc-825.24/nls/FreeBSD/msgcat.h";
    hash = "sha256-cNPkITU2rNWUkoqOvvcyXtEndyPqld2NtF2No4XzgiE=";
  };

  compatHeaders = symlinkJoin {
    name = "adv-cmds-compat-headers";
    paths = [
      (writeTextDir "tzfile.h" ''
        #ifndef _TZFILE_H_
        #define _TZFILE_H_
        #define SECSPERMIN 60
        #define MINSPERHOUR 60
        #define HOURSPERDAY 24
        #define SECSPERHOUR (SECSPERMIN * MINSPERHOUR)
        #define SECSPERDAY ((long)SECSPERHOUR * HOURSPERDAY)
        #endif
      '')
      (writeTextDir "sys/resourcevar.h" ''
        #ifndef _SYS_RESOURCEVAR_H_
        #define _SYS_RESOURCEVAR_H_
        #endif
      '')
      (writeTextDir "mach/shared_memory_server.h" ''
        #ifndef _MACH_SHARED_MEMORY_SERVER_H_
        #define _MACH_SHARED_MEMORY_SERVER_H_
        #define GLOBAL_SHARED_TEXT_SEGMENT 0x90000000U
        #define SHARED_TEXT_REGION_SIZE    0x10000000
        #define SHARED_DATA_REGION_SIZE    0x10000000
        #endif
      '')
      (writeTextDir "get_compat.h" ''
        #ifndef _GET_COMPAT_H_
        #define _GET_COMPAT_H_
        #define COMPAT_MODE(func, mode) (1)
        #endif
      '')
    ];
  };

  cBins = [
    "cap_mkdb"
    "finger"
    "gencat"
    "last"
    "lsvfs"
    "ps"
    "whois"
  ];
in
mkPackage (finalAttrs: {
  inherit (sources.adv-cmds) pname version src;
  revision = "1";
  dontConfigure = true;
  useLibcxx = true;

  nativeBuildInputs = [
    hostPkgs.bison
    hostPkgs.flex
  ];

  runtimeDeps = [ perl ];

  cflags = [ "-I${compatHeaders}" ];

  postPatch = ''
    cp "${collateH}" colldef/collate.h
    cp "${msgcatH}" gencat/msgcat.h
    substituteInPlace colldef/scan.l \
      --replace-fail 'static orderpass = 0;' 'static int orderpass = 0;'
    for f in ps/*.c ps/*.h; do
      substituteInPlace "$f" \
        --replace-quiet '#include <sys/user.h>' '/* ios6: no sys/user.h */'
    done
  '';

  buildPhase = ''
    runHook preBuild
    mkdir -p build

    for bin in ${toString cBins}; do
      echo "Building $bin..."
      $CC $CFLAGS -D'__FBSDID(x)=' -I"$bin" -o "build/$bin" "$bin"/*.c $LDFLAGS
    done

    echo "Building colldef..."
    mkdir -p build/colldef
    echo 'int yywrap(void) { return 1; }' > build/colldef/yywrap.c
    yacc -d -o build/colldef/y.tab.c colldef/parse.y
    flex -o build/colldef/scan.c colldef/scan.l
    $CC $CFLAGS -D'__FBSDID(x)=' -Icolldef -Ibuild/colldef \
      -o build/colldef_out build/colldef/y.tab.c build/colldef/scan.c build/colldef/yywrap.c $LDFLAGS

    echo "Building mklocale..."
    mkdir -p build/mklocale
    yacc -d -o build/mklocale/y.tab.c mklocale/yacc.y
    flex -o build/mklocale/lex.c mklocale/lex.l
    $CC $CFLAGS -D'__FBSDID(x)=' -Imklocale -Ibuild/mklocale \
      -o build/mklocale_out build/mklocale/y.tab.c build/mklocale/lex.c $LDFLAGS

    echo "Building locale..."
    $CXX $CXXFLAGS -o build/locale locale/locale.cc $LDFLAGS

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out${spec.defaultPrefix}/bin" \
      "$out${spec.defaultPrefix}/share/man/man1" \
      "$out${spec.defaultPrefix}/share/man/man5"

    for bin in ${toString cBins} locale; do
      install -m 0755 "build/$bin" "$out${spec.defaultPrefix}/bin/$bin"
    done
    install -m 0755 build/colldef_out "$out${spec.defaultPrefix}/bin/colldef"
    install -m 0755 build/mklocale_out "$out${spec.defaultPrefix}/bin/mklocale"
    install -m 0755 localedef/localedef.pl "$out${spec.defaultPrefix}/bin/localedef"

    for m in */*.1; do
      case "$m" in
        stty/*|tabs/*|tty/*|pkill/*) continue ;;
      esac
      install -m 0644 "$m" "$out${spec.defaultPrefix}/share/man/man1/"
    done
    install -m 0644 finger/finger.conf.5 "$out${spec.defaultPrefix}/share/man/man5/"
    runHook postInstall
  '';

  debian.control = {
    Name = "Advanced Commands";
    Section = "Utilities";
    Priority = "optional";
  };

  meta = {
    description = "Apple advanced CLI utilities (locale, localedef, ps, whois)";
    longDescription = ''
      Selected utilities from Apple's adv_cmds distribution: cap_mkdb, colldef,
      finger, gencat, last, locale, localedef, lsvfs, mklocale, ps, and whois.
    '';
    homepage = "https://github.com/apple-oss-distributions/adv_cmds";
  };
})
