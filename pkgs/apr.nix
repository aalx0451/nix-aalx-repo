{
  sources,
  mkPackage,
  hostPkgs,
}:

mkPackage (finalAttrs: {
  inherit (sources.apr) pname version src;
  revision = "3";
  devPackageName = "libapr-dev";
  buildSystem = "autotools";
  isLibrary = true;

  env.CC_FOR_BUILD = "${hostPkgs.stdenv.cc}/bin/cc";

  configureFlags = [
    "ac_cv_file__dev_zero=yes"
    "ac_cv_func_setpgrp_void=yes"
    "ac_cv_func_fdatasync=no"
    "ac_cv_strerror_r_rc_int=yes"
    "apr_cv_process_shared_works=yes"
    "apr_cv_mutex_robust_shared=no"
    "apr_cv_tcp_nodelay_with_cork=no"
    "ac_cv_sizeof_struct_iovec=8"
  ];

  debian.control = {
    Name = "Apache Portable Runtime";
    Section = "Development";
    Package = "libapr1";
    Provides = [
      "libapr"
      "apr"
      "apr-lib"
    ];
    Replaces = [
      "libapr"
      "apr"
      "apr-lib"
    ];
  };

  meta = {
    description = "Platform abstraction library for Apache projects";
    longDescription = ''
      Provides a consistent, platform-independent interface to OS services such as
      files, networking, threads, memory pools, and process management.
    '';
    homepage = "https://apr.apache.org/";
  };
})
