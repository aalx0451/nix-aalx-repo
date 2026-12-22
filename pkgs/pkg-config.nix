{
  sources,
  mkPackage,
  libiconv,
}:

mkPackage (finalAttrs: {
  inherit (sources.pkg-config) pname version src;
  revision = "1";
  buildSystem = "autotools";

  targetDeps = [ libiconv ];

  cflags = [
    "-Wno-int-conversion"
  ];

  postPatch = ''
    substituteInPlace glib/glib/genviron.c \
      --replace-fail "#define environ (*_NSGetEnviron())" $'extern char ***_NSGetEnviron(void);\n#define environ (*_NSGetEnviron())'
  '';

  configureFlags = [
    "--with-internal-glib"
    "--disable-host-tool"
    "glib_cv_stack_grows=no"
    "glib_cv_uscore=no"
    "ac_cv_func_posix_getpwuid_r=yes"
    "ac_cv_func_posix_getgrgid_r=yes"
  ];

  debian.control = {
    Name = "pkg-config";
    Section = "Development";
  };

  meta = {
    description = "Helper tool for querying compiler and linker flags";
    longDescription = ''
      Reads .pc metadata files to emit compiler include and linker flags for
      installed development libraries.
    '';
    homepage = "https://www.freedesktop.org/wiki/Software/pkg-config/";
  };
})
