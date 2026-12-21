{
  sources,
  mkPackage,
  hostPkgs,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.debianutils) pname version src;
  revision = "1";
  buildSystem = "autotools";

  nativeBuildInputs = [
    hostPkgs.autoconf
    hostPkgs.automake
  ];

  postPatch = ''
    substituteInPlace Makefile.am \
      --replace-fail 'SUBDIRS = po4a' 'SUBDIRS ='
  '';

  preConfigure = ''
    autoreconf -fi
  '';

  # Omit which.debianutils so shell-cmds can own /usr/bin/which cleanly.
  postInstall = ''
    rm -f "$out${spec.defaultPrefix}/bin/which" \
          "$out${spec.defaultPrefix}/bin/which.debianutils" \
          "$out${spec.defaultPrefix}/share/man/man1/which.1"* \
          "$out${spec.defaultPrefix}/share/man/man1/which.debianutils.1"* \
          "$out${spec.defaultPrefix}/share/man/*/man1/which"*
    rm -f "$out${spec.defaultPrefix}/sbin/installkernel" \
          "$out${spec.defaultPrefix}/share/man/man8/installkernel.8"*
  '';

  debian.control = {
    Name = "Debian Utilities";
    Priority = "required";
    Section = "Utilities";
  };

  meta = {
    description = "Miscellaneous utilities specific to Debian";
    longDescription = ''
      Small utilities primarily used by Debian packaging and maintainer scripts,
      including run-parts, tempfile, savelog, and ischroot.
    '';
    homepage = "https://tracker.debian.org/pkg/debianutils";
  };
})
