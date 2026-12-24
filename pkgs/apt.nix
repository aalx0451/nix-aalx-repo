{
  sources,
  mkPackage,
  hostPkgs,
  writeText,
  libressl,
  zlib,
  bzip2,
  xz,
  lz4,
  zstd,
  xxhash,
  json-c,
  libiconv,
  dpkg,
  spec,
}:

let
  # iOS 6 lacks POSIX.1-2008 *at() functions; emulate them via F_GETPATH.
  ios6CompatHeader = writeText "apt-ios6-compat.h" ''
    #ifndef APT_IOS6_COMPAT_H
    #define APT_IOS6_COMPAT_H
    #ifndef BIND_8_COMPAT
    #define BIND_8_COMPAT 1
    #endif
    #include <dirent.h>
    #include <errno.h>
    #include <fcntl.h>
    #include <limits.h>
    #include <libkern/OSByteOrder.h>
    #include <netdb.h>
    #include <stdarg.h>
    #include <stdio.h>
    #include <string.h>
    #include <sys/stat.h>
    #include <unistd.h>

    static inline int getservbyport_r(int port, const char *proto,
                                      struct servent *result_buf,
                                      char *buf, size_t buflen,
                                      struct servent **result) {
      (void)buf;
      (void)buflen;
      struct servent *s = getservbyport(port, proto);
      if (!s) {
        *result = NULL;
        return ENOENT;
      }
      *result_buf = *s;
      *result = result_buf;
      return 0;
    }

    #ifndef htobe16
    #define htobe16(x) OSSwapHostToBigInt16(x)
    #define htole16(x) OSSwapHostToLittleInt16(x)
    #define be16toh(x) OSSwapBigToHostInt16(x)
    #define le16toh(x) OSSwapLittleToHostInt16(x)
    #define htobe32(x) OSSwapHostToBigInt32(x)
    #define htole32(x) OSSwapHostToLittleInt32(x)
    #define be32toh(x) OSSwapBigToHostInt32(x)
    #define le32toh(x) OSSwapLittleToHostInt32(x)
    #define htobe64(x) OSSwapHostToBigInt64(x)
    #define htole64(x) OSSwapHostToLittleInt64(x)
    #define be64toh(x) OSSwapBigToHostInt64(x)
    #define le64toh(x) OSSwapLittleToHostInt64(x)
    #endif

    static inline char *_apt_ios6_strchrnul(const char *s, int c) {
      while (*s && *s != (char)c) s++;
      return (char *)s;
    }
    #define strchrnul _apt_ios6_strchrnul

    static inline void *_apt_ios6_memrchr(const void *s, int c, size_t n) {
      const unsigned char *p = (const unsigned char *)s + n;
      while (n--) {
        if (*--p == (unsigned char)c) return (void *)p;
      }
      return NULL;
    }
    #ifdef __cplusplus
    inline const void *memrchr(const void *s, int c, size_t n) { return _apt_ios6_memrchr(s, c, n); }
    inline void *memrchr(void *s, int c, size_t n) { return _apt_ios6_memrchr(s, c, n); }
    #else
    #define memrchr _apt_ios6_memrchr
    #endif

    #ifndef AT_FDCWD
    #define AT_FDCWD (-2)
    #endif
    #ifndef AT_EACCESS
    #define AT_EACCESS 0x10
    #endif
    #ifndef AT_SYMLINK_NOFOLLOW
    #define AT_SYMLINK_NOFOLLOW 0x20
    #endif
    #ifndef AT_REMOVEDIR
    #define AT_REMOVEDIR 0x80
    #endif
    #ifndef O_CLOEXEC
    #define O_CLOEXEC 0
    #endif

    static inline int _apt_ios6_resolve_at(int fd, const char *path, char out[PATH_MAX]) {
      if (path && path[0] == '/') {
        snprintf(out, PATH_MAX, "%s", path);
        return 0;
      }
      if (fd == AT_FDCWD) {
        snprintf(out, PATH_MAX, "%s", path ? path : ".");
        return 0;
      }
      char base[PATH_MAX];
      if (fcntl(fd, F_GETPATH, base) == -1) return -1;
      snprintf(out, PATH_MAX, "%s/%s", base, path ? path : ".");
      return 0;
    }

    static inline DIR *fdopendir(int fd) {
      char base[PATH_MAX];
      if (fcntl(fd, F_GETPATH, base) == -1) return NULL;
      return opendir(base);
    }

    static inline int openat(int fd, const char *path, int flags, ...) {
      char full[PATH_MAX];
      if (_apt_ios6_resolve_at(fd, path, full) == -1) return -1;
      if (flags & O_CREAT) {
        va_list ap;
        va_start(ap, flags);
        mode_t mode = (mode_t)va_arg(ap, int);
        va_end(ap);
        return open(full, flags, mode);
      }
      return open(full, flags);
    }

    static inline int fstatat(int fd, const char *path, struct stat *st, int flags) {
      char full[PATH_MAX];
      if (_apt_ios6_resolve_at(fd, path, full) == -1) return -1;
      return (flags & AT_SYMLINK_NOFOLLOW) ? lstat(full, st) : stat(full, st);
    }

    static inline int unlinkat(int fd, const char *path, int flags) {
      char full[PATH_MAX];
      if (_apt_ios6_resolve_at(fd, path, full) == -1) return -1;
      return (flags & AT_REMOVEDIR) ? rmdir(full) : unlink(full);
    }

    static inline int faccessat(int fd, const char *path, int mode, int flags) {
      (void)flags;
      char full[PATH_MAX];
      if (_apt_ios6_resolve_at(fd, path, full) == -1) return -1;
      return access(full, mode);
    }
    #endif
  '';
in
mkPackage (finalAttrs: {
  inherit (sources.apt) pname version src;
  revision = "5";
  buildSystem = "cmake";
  useLibcxx = true;
  isLibrary = true;
  splitDev = false;

  nativeBuildInputs = [
    hostPkgs.pkg-config
    hostPkgs.perl
    hostPkgs.triehash
  ];

  targetDeps = [
    libressl
    zlib
    bzip2
    xz
    lz4
    zstd
    xxhash
    json-c
    libiconv
  ];
  runtimeDeps = [
    libressl
    lz4
    zstd
    xxhash
    json-c
    dpkg
  ];

  cxxflags = [
    "-include"
    "${ios6CompatHeader}"
    "-I${libiconv}${spec.defaultPrefix}/include"
    "-I${xxhash}${spec.defaultPrefix}/include"
    "-I${json-c}${spec.defaultPrefix}/include"
  ];

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'find_package(Berkeley REQUIRED)' 'find_package(Berkeley)' \
      --replace-fail 'add_subdirectory(ftparchive)' '# add_subdirectory(ftparchive)'
    substituteInPlace CMake/apti18n.h.in \
      --replace-fail 'setlocale(int, const char*) throw()' 'setlocale(int, const char*)'
    substituteInPlace apt-pkg/CMakeLists.txt \
      --replace-fail 'add_library(apt-pkg SHARED)' 'add_library(apt-pkg STATIC)' \
      --replace-fail 'target_link_libraries(apt-pkg PRIVATE -Wl,-version-script="''${CMAKE_CURRENT_BINARY_DIR}/versionscript")' '# darwin: no -version-script'
    substituteInPlace apt-private/CMakeLists.txt \
      --replace-fail 'add_library(apt-private SHARED)' 'add_library(apt-private STATIC)' \
      --replace-fail 'add_version_script(apt-private)' '# darwin: no -version-script'
    substituteInPlace apt-pkg/contrib/fileutl.cc \
      --replace-fail '.size = zstd_buffer.size(),' '.size = static_cast<size_t>(zstd_buffer.size()),' \
      --replace-fail '.size = Size,' '.size = static_cast<size_t>(Size),'
    substituteInPlace apt-pkg/deb/dpkgpm.cc \
      --replace-fail $'\t       if (ioctl(d->master, TIOCSWINSZ, &win) < 0)\n\t\t  _error->Errno("ioctl", "Setting TIOCSWINSZ for master fd %d failed!", d->master);\n\t    }\n\t    if (tcsetattr(d->master, TCSANOW, &d->tt) == -1)\n\t       _error->Errno("tcsetattr", "Setting in Start via TCSANOW for master fd %d failed!", d->master);' $'\t       /* Darwin/iOS rejects TIOCSWINSZ and tcsetattr on the pty master fd. */\n\t       int _tmp_slave = open(slave_name, O_RDWR | O_NOCTTY);\n\t       if (_tmp_slave >= 0) {\n\t\t  ioctl(_tmp_slave, TIOCSWINSZ, &win);\n\t\t  tcsetattr(_tmp_slave, TCSANOW, &d->tt);\n\t\t  close(_tmp_slave);\n\t       }\n\t    }'
    substituteInPlace methods/connect.cc \
      --replace-fail 'SSL_has_pending(ssl)' 'SSL_pending(ssl)' \
      --replace-fail 'SSL_CTX_load_verify_file(ctx, fileinfo.c_str())' 'SSL_CTX_load_verify_locations(ctx, fileinfo.c_str(), nullptr)' \
      --replace-fail $'      BIO_up_ref(bio); // the following take one reference each\n      SSL_set0_rbio(tlsFd->ssl, bio);\n      SSL_set0_wbio(tlsFd->ssl, bio);' '      SSL_set_bio(tlsFd->ssl, bio, bio);'
  '';

  cmakeFlags = [
    "-DREQUIRE_MERGED_USR=OFF"
    "-DWITH_DOC=OFF"
    "-DWITH_TESTS=OFF"
    "-DWITH_HEGEL_TESTS=OFF"
    "-DUSE_NLS=OFF"
    "-DCOMMON_ARCH=${spec.debianArch}"
    "-DDPKG_DATADIR=${spec.defaultPrefix}/share/dpkg"
    "-DROOT_GROUP=wheel"
    "-DCMAKE_INSTALL_PREFIX=${spec.defaultPrefix}"
    "-DCMAKE_INSTALL_SYSCONFDIR=/etc"
    "-DCMAKE_INSTALL_LOCALSTATEDIR=/var"
  ];

  debian = {
    control = {
      Name = "APT";
      Priority = "important";
      Section = "Packaging";
    };
    scripts.postinst = ''
      #!/bin/sh
      set -e

      id_exists() {
        file="$1"
        target="$2"
        while IFS=: read -r _name _pass _id _rest; do
          if [ "$_id" = "$target" ]; then
            return 0
          fi
        done < "$file"
        return 1
      }

      find_free_id() {
        file="$1"
        id=142
        while [ "$id" -lt 250 ]; do
          if ! id_exists "$file" "$id"; then
            echo "$id"
            return 0
          fi
          id=$((id + 1))
        done
        return 1
      }

      get_existing_id() {
        file="$1"
        want="$2"
        while IFS=: read -r _name _pass _id _rest; do
          if [ "$_name" = "$want" ]; then
            echo "$_id"
            return 0
          fi
        done < "$file"
        return 1
      }

      apt_gid=""
      if [ -f /etc/group ]; then
        if ! apt_gid=$(get_existing_id /etc/group _apt); then
          apt_gid=$(find_free_id /etc/group) || apt_gid=""
          if [ -n "$apt_gid" ]; then
            printf '_apt:*:%s:\n' "$apt_gid" >> /etc/group
          fi
        fi
      fi

      if [ -n "$apt_gid" ] && [ -f /etc/master.passwd ]; then
        if ! grep -q '^_apt:' /etc/master.passwd; then
          apt_uid=$(find_free_id /etc/master.passwd) || apt_uid=""
          if [ -n "$apt_uid" ]; then
            shell="/sbin/nologin"
            [ -x "$shell" ] || shell="/usr/bin/false"
            printf '_apt:*:%s:%s::0:0:APT Sandbox:/nonexistent:%s\n' "$apt_uid" "$apt_gid" "$shell" >> /etc/master.passwd
            if [ -x /usr/sbin/pwd_mkdb ]; then
              /usr/sbin/pwd_mkdb -p /etc/master.passwd
            elif [ -f /etc/passwd ] && ! grep -q '^_apt:' /etc/passwd; then
              printf '_apt:*:%s:%s:APT Sandbox:/nonexistent:%s\n' "$apt_uid" "$apt_gid" "$shell" >> /etc/passwd
            fi
          fi
        fi
      elif [ -n "$apt_gid" ] && [ -f /etc/passwd ] && ! grep -q '^_apt:' /etc/passwd; then
        apt_uid=$(find_free_id /etc/passwd) || apt_uid=""
        if [ -n "$apt_uid" ]; then
          shell="/sbin/nologin"
          [ -x "$shell" ] || shell="/usr/bin/false"
          printf '_apt:*:%s:%s:APT Sandbox:/nonexistent:%s\n' "$apt_uid" "$apt_gid" "$shell" >> /etc/passwd
        fi
      fi
    '';
  };

  meta = {
    description = "Advanced Package Tool for Debian packages";
    longDescription = ''
      Command-line interface for searching, installing, upgrading, and removing
      Debian packages (apt, apt-get, apt-cache, apt-mark, apt-config).
    '';
    homepage = "https://salsa.debian.org/apt-team/apt";
  };
})
