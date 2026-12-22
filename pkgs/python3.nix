{
  lib,
  sources,
  mkPackage,
  hostPkgs,
  gettext,
  ncurses,
  libressl,
  bzip2,
  readline,
  libuuid,
  sqlite3,
  xz,
  libffi,
  zlib,
  zstd,
  spec,
}:

let
  inherit (sources.python3) pname version src;

  hostPython3 = hostPkgs.stdenv.mkDerivation {
    pname = "python3-host";
    inherit version src;
    env.NIX_CFLAGS_COMPILE = "-Wno-error";
    configureFlags = [
      "--disable-ipv6"
      "--without-ensurepip"
    ];
  };
in
mkPackage {
  inherit pname version src;
  revision = "3";
  buildSystem = "autotools";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libpython3.15";
  libProvides = [ "python3-lib" ];
  libReplaces = [ "python3-lib" ];
  devPaths = [ "${lib.removePrefix "/" spec.defaultPrefix}/lib/python3.15/config-*/libpython*.a" ];

  postPatch = ''
        substituteInPlace configure \
          --replace-fail 'as_fn_error $? "cross build not supported for $host" "$LINENO" 5' 'MACHDEP="darwin"' \
          --replace-warn "Unexpected output of 'arch' on macOS" "Unexpected" \
          --replace-warn 'case `/usr/bin/arch` in' 'case i386 in'
        substituteInPlace Python/pylifecycle.c \
          --replace-fail $'#  if defined(TARGET_OS_IPHONE) && TARGET_OS_IPHONE\n#    define HAS_APPLE_SYSTEM_LOG 1' $'#  if defined(TARGET_OS_IPHONE) && TARGET_OS_IPHONE\n#    define HAS_APPLE_SYSTEM_LOG 0'
        # Darwin ARMv7 aligns uint64_t to 4 bytes, so Clang lowers 64-bit atomics
        # to generic libatomic calls that do not exist on iOS 6.
        cat >> Python/qsbr.c <<'EOF'

    #include <pthread.h>
    #include <stdbool.h>
    #include <string.h>

    static pthread_mutex_t _ios6_atomic_mutex = PTHREAD_MUTEX_INITIALIZER;

    void ios6_atomic_load(size_t size, const void *src, void *dest, int model) __asm__("___atomic_load");
    void ios6_atomic_load(size_t size, const void *src, void *dest, int model) {
        (void)model;
        pthread_mutex_lock(&_ios6_atomic_mutex);
        memcpy(dest, src, size);
        pthread_mutex_unlock(&_ios6_atomic_mutex);
    }

    void ios6_atomic_store(size_t size, void *dest, const void *src, int model) __asm__("___atomic_store");
    void ios6_atomic_store(size_t size, void *dest, const void *src, int model) {
        (void)model;
        pthread_mutex_lock(&_ios6_atomic_mutex);
        memcpy(dest, src, size);
        pthread_mutex_unlock(&_ios6_atomic_mutex);
    }

    void ios6_atomic_exchange(size_t size, void *ptr, const void *val, void *ret, int model) __asm__("___atomic_exchange");
    void ios6_atomic_exchange(size_t size, void *ptr, const void *val, void *ret, int model) {
        (void)model;
        pthread_mutex_lock(&_ios6_atomic_mutex);
        memcpy(ret, ptr, size);
        memcpy(ptr, val, size);
        pthread_mutex_unlock(&_ios6_atomic_mutex);
    }

    bool ios6_atomic_compare_exchange(size_t size, void *ptr, void *expected,
                                      const void *desired, int success, int failure) __asm__("___atomic_compare_exchange");
    bool ios6_atomic_compare_exchange(size_t size, void *ptr, void *expected,
                                      const void *desired, int success, int failure) {
        (void)success;
        (void)failure;
        pthread_mutex_lock(&_ios6_atomic_mutex);
        if (memcmp(ptr, expected, size) == 0) {
            memcpy(ptr, desired, size);
            pthread_mutex_unlock(&_ios6_atomic_mutex);
            return true;
        }
        memcpy(expected, ptr, size);
        pthread_mutex_unlock(&_ios6_atomic_mutex);
        return false;
    }
    EOF
  '';

  nativeBuildInputs = [
    hostPython3
    hostPkgs.pkg-config
    hostPkgs.binutils-unwrapped
  ];
  targetDeps = [
    gettext
    ncurses
    libressl
    bzip2
    readline
    libuuid
    sqlite3
    xz
    libffi
    zlib
    zstd
  ];
  runtimeDeps = [
    ncurses
    libressl
    readline
    libuuid
    libffi
    zstd
  ];

  cppflags = [
    "-I${libuuid}${spec.defaultPrefix}/include/uuid"
  ];
  ldflags = [
    "-lintl"
    "-liconv"
  ];

  preConfigure = ''
    mkdir -p "$TMPDIR/bin"
    ln -sf "${hostPkgs.binutils-unwrapped}/bin/readelf" "$TMPDIR/bin/${spec.cctoolsTarget}-readelf"
    export PATH="$TMPDIR/bin:$PATH"
  '';

  configureFlags = [
    "--build=x86_64-pc-linux-gnu"
    "--with-build-python=${hostPython3}/bin/python3"
    "--enable-shared"
    "--enable-ipv6"
    "--without-ensurepip"
    "PYTHON_FOR_BUILD=${hostPython3}/bin/python3"
    "MACHDEP=darwin"
    "ac_sys_system=Darwin"
    "ac_sys_release=11"
    "ac_cv_file__dev_ptmx=yes"
    "ac_cv_file__dev_ptc=no"
    "ac_cv_func_sendfile=no"
    "ac_cv_libatomic_needed=no"
    "py_cv_module__scproxy=n/a"
  ];

  postInstall = ''
    rm -f "$out${spec.defaultPrefix}/bin/2to3" "$out${spec.defaultPrefix}/bin/idle3" "$out${spec.defaultPrefix}/bin/pydoc3"
    rm -rf "$out${spec.defaultPrefix}/lib/python3.15/test" \
           "$out${spec.defaultPrefix}/lib/python3.15/idlelib"
  '';

  debian.control = {
    Name = "Python 3";
    Priority = "optional";
    Section = "Development";
  };

  meta = {
    description = "Interpreted, interactive, object-oriented programming language";
    longDescription = ''
      Python 3 interpreter and standard library for scripting and automation.
      The shared runtime library lives in libpython3.15.
    '';
    homepage = "https://www.python.org/";
  };
}
