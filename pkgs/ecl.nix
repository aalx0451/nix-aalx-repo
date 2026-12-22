{
  mkPackage,
  hostPkgs,
  writeText,
  libffi,
  gmp,
  spec,
}:

let
  inherit (hostPkgs.ecl) pname version src;

  hostEcl = hostPkgs.stdenv.mkDerivation {
    pname = "ecl-host";
    inherit version src;
    env.NIX_CFLAGS_COMPILE = "-std=gnu11";
    buildInputs = [
      hostPkgs.gmp
      hostPkgs.libffi
    ];
    configureFlags = [
      "--with-system-gmp"
      "--with-dffi=system"
      "--disable-threads"
      "--enable-manual=no"
    ];
  };

  crossConfig = writeText "ecl-ios6-cross_config" ''
    ECL_STACK_DIR=down
    CL_FIXNUM_TYPE=int
    CL_FIXNUM_BITS=32
    CL_FIXNUM_MAX=536870911L
    CL_FIXNUM_MIN=-536870912L
    CL_SHORT_BITS=16
    CL_INT_BITS=32
    CL_LONG_BITS=32
    ECL_BIGENDIAN=no
    ECL_NEWLINE=LF
    ECL_FILE_CNT=3
    ECL_STDINT_HEADER="#include <stdint.h>"
    ECL_UINT8_T=uint8_t
    ECL_UINT16_T=uint16_t
    ECL_UINT32_T=uint32_t
    ECL_UINT64_T=uint64_t
    ECL_INT8_T=int8_t
    ECL_INT16_T=int16_t
    ECL_INT32_T=int32_t
    ECL_INT64_T=int64_t
    ECL_LONG_LONG_BITS=64
    ECL_WORKING_ENVIRON=yes
    ECL_TO_RUN=${hostEcl}/bin/ecl
  '';
in
mkPackage {
  inherit pname version src;
  revision = "2";
  buildSystem = "autotools";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libecl26";
  libProvides = [ "ecl-lib" ];
  libReplaces = [ "ecl-lib" ];

  targetDeps = [
    libffi
    gmp
  ];
  runtimeDeps = [
    libffi
    gmp
  ];

  configureFlags = [
    "--with-system-gmp"
    "--with-gmp-prefix=${gmp}${spec.defaultPrefix}"
    "--with-libffi-prefix=${libffi}${spec.defaultPrefix}"
    "--with-dffi=system"
    "--with-cross-config=${crossConfig}"
    "--disable-threads"
    "--enable-manual=no"
  ];

  debian.control = {
    Name = "ECL";
    Section = "Development";
  };

  meta = {
    description = "Embeddable Common Lisp compiler and runtime";
    longDescription = ''
      ANSI Common Lisp implementation designed to be embedded in C applications
      or used standalone as an interpreter and C-based native compiler.
    '';
    homepage = "https://ecl.common-lisp.dev/";
  };
}
