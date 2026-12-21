{
  sources,
  mkPackage,
}:

mkPackage (finalAttrs: {
  inherit (sources.npth) pname version src;
  revision = "2";
  devPackageName = "libnpth-dev";
  buildSystem = "autotools";
  isLibrary = true;

  debian.control = {
    Name = "New GNU Portable Threads";
    Section = "Security";
    Package = "libnpth0";
    Provides = [
      "libnpth"
      "npth"
    ];
    Replaces = [
      "libnpth"
      "npth"
    ];
  };

  meta = {
    description = "Non-preemptive threads library for GnuPG";
    longDescription = ''
      New GNU Portable Threads library providing cooperative multithreading
      synchronized cleanly with standard POSIX APIs for GnuPG.
    '';
    homepage = "https://www.gnupg.org/software/npth/";
  };
})
