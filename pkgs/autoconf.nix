{
  sources,
  mkPackage,
  hostPkgs,
  m4,
}:

mkPackage (finalAttrs: {
  inherit (sources.autoconf) pname version src;
  revision = "1";
  buildSystem = "autotools";

  nativeBuildInputs = [
    hostPkgs.m4
    hostPkgs.perl
  ];
  runtimeDeps = [ m4 ];

  debian.control = {
    Name = "Autoconf";
    Section = "Development";
  };

  meta = {
    description = "Automatic configure script generator";
    longDescription = ''
      Generates portable POSIX shell configure scripts from template files to
      adapt source packages to Unix-like systems without requiring GNU Autoconf.
    '';
    homepage = "https://www.gnu.org/software/autoconf/";
  };
})
