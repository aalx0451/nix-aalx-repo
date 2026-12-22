{
  sources,
  mkPackage,
  hostPkgs,
  libgpg-error,
  libgcrypt,
  libassuan,
  libksba,
  npth,
  gettext,
  libiconv,
  readline,
  zlib,
  bzip2,
  sqlite3,
  gnutls,
  spec,
}:

let
  gnupgSrc = sources.gnupg;
in
mkPackage (finalAttrs: {
  inherit (gnupgSrc) pname version src;
  revision = "1";
  buildSystem = "autotools";

  nativeBuildInputs = [ hostPkgs.pkg-config ];

  env = {
    GPGRT_CONFIG = "${libgpg-error}${spec.defaultPrefix}/bin/gpgrt-config";
    ac_cv_path_NPTH_CONFIG = toString (
      hostPkgs.writeShellScript "npth-config" ''
        case "$1" in
          --version|--modversion) echo "${npth.version}" ;;
          --api-version) echo "1" ;;
          --cflags) echo "-I${npth}${spec.defaultPrefix}/include" ;;
          --libs) echo "-L${npth}${spec.defaultPrefix}/lib -lnpth" ;;
          --exists) exit 0 ;;
          *) exit 1 ;;
        esac
      ''
    );
  };

  targetDeps = [
    libgpg-error
    libgcrypt
    libassuan
    libksba
    npth
    gettext
    libiconv
    readline
    zlib
    bzip2
    sqlite3
    gnutls
  ];
  runtimeDeps = [
    libgpg-error
    libgcrypt
    libassuan
    libksba
    npth
    readline
    gnutls
  ];

  postPatch = ''
    substituteInPlace tools/gpgtar-extract.c \
      --replace-fail '#include <dirent.h>' $'#include <dirent.h>\n#include <fcntl.h>\n#include <limits.h>\nstatic inline DIR *fdopendir(int fd) { char base[PATH_MAX]; if (fcntl(fd, F_GETPATH, base) == -1) return NULL; return opendir(base); }'
  '';

  configureFlags = [
    "--sysconfdir=/etc"
    "--localstatedir=/var"
    "--with-libgpg-error-prefix=${libgpg-error}${spec.defaultPrefix}"
    "--with-libgcrypt-prefix=${libgcrypt}${spec.defaultPrefix}"
    "--with-libassuan-prefix=${libassuan}${spec.defaultPrefix}"
    "--with-ksba-prefix=${libksba}${spec.defaultPrefix}"
    "--with-libiconv-prefix=${libiconv}${spec.defaultPrefix}"
    "--with-libintl-prefix=${gettext}${spec.defaultPrefix}"
    "--with-readline=${readline}${spec.defaultPrefix}"
    "--with-zlib=${zlib}${spec.defaultPrefix}"
    "--with-bzip2=${bzip2}${spec.defaultPrefix}"
    "--disable-doc"
    "--disable-tests"
    "--disable-ccid-driver"
    "--disable-ldap"
    "--disable-ntbtls"
    "--enable-gnutls"
  ];

  debian.control = {
    Name = "GnuPG";
    Section = "Security";
    Provides = [ "gpgv" ];
  };

  meta = {
    description = "GNU Privacy Guard for OpenPGP encryption and signing";
    longDescription = ''
      Complete OpenPGP implementation for encrypting, decrypting, signing, and
      verifying data and managing keys, including gpg, gpgv, and gpg-agent.
    '';
    homepage = "https://www.gnupg.org/";
  };
})
