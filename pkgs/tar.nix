{
  sources,
  mkPackage,
  gettext,
  libiconv,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.tar) pname version src;
  revision = "2";
  buildSystem = "autotools";

  targetDeps = [
    gettext
    libiconv
  ];

  ldflags = [
    "-lintl"
    "-liconv"
  ];

  configureFlags = [
    "--with-libiconv-prefix=${libiconv}${spec.defaultPrefix}"
    "--with-libintl-prefix=${gettext}${spec.defaultPrefix}"
    "--disable-year2038"
  ];

  debian.control = {
    Name = "GNU Tar";
    Priority = "required";
    Section = "Archiving";
    Depends = [
      "gzip"
    ];
    Suggests = [
      "bzip2"
      "lzma"
      "zstd"
    ];
  };

  meta = {
    description = "Utility for creating and extracting tar archives";
    longDescription = ''
      GNU tar utility for creating, inspecting, and extracting tape and file
      archives with gzip, bzip2, xz, and zstd support.
    '';
    homepage = "https://www.gnu.org/software/tar/";
  };
})
