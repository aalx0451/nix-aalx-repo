{
  sources,
  mkPackage,
  hostPkgs,
  zlib,
  bzip2,
  xz,
  ncurses,
  gettext,
  libiconv,
  libmd,
  diffutils,
  tar,
  gzip,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.dpkg) pname version src;
  revision = "3";
  buildSystem = "autotools";
  useLibcxx = true;

  nativeBuildInputs = [
    hostPkgs.pkg-config
    hostPkgs.perl
    hostPkgs.gettext
  ];

  postPatch = ''
    substituteInPlace configure \
      --replace-fail 'dpkg_arch=$(PERL=$PERL ''${CONFIG_SHELL-/bin/sh} "$srcdir/build-aux/run-script" scripts/dpkg-architecture.pl -t$host -qDEB_HOST_ARCH 2>/dev/null)' 'dpkg_arch=${spec.debianArch}'
    substituteInPlace src/main/help.c \
      --replace-fail '"update_dyld_shared_cache",' '/* ios6: no update_dyld_shared_cache */'
  '';

  targetDeps = [
    zlib
    bzip2
    xz
    ncurses
    gettext
    libiconv
    libmd
  ];
  runtimeDeps = [
    diffutils
    gzip
    libmd
    tar
  ];

  configureFlags = [
    "--sysconfdir=/etc"
    "--localstatedir=/var"
    "--with-admindir=/var/lib/dpkg"
    "--disable-start-stop-daemon"
    "--disable-dselect"
    "--disable-update-alternatives"
    "--with-libz"
    "--with-libbz2"
    "--with-liblzma"
    "--without-libselinux"
    "--with-libmd"
    "--with-libiconv-prefix=${libiconv}${spec.defaultPrefix}"
    "--with-libintl-prefix=${gettext}${spec.defaultPrefix}"
  ];

  postInstall = ''
    for f in "$out${spec.defaultPrefix}/bin/"* "$out${spec.defaultPrefix}/libexec/"*/*; do
      if [ -f "$f" ] && head -c 2 "$f" | grep -q '^#!'; then
        sed -i '1s|^#!.*/perl$|#!${spec.defaultPrefix}/bin/perl|' "$f"
      fi
    done
  '';

  debian.control = {
    Name = "dpkg";
    Priority = "required";
    Section = "Packaging";
  };

  meta = {
    description = "Debian package management system";
    longDescription = ''
      Core Debian package manager providing dpkg, dpkg-deb, dpkg-query,
      dpkg-split, and dpkg-trigger for installing and inspecting .deb archives.
    '';
    homepage = "https://wiki.debian.org/Teams/Dpkg";
  };
})
