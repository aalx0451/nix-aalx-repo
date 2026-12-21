{
  sources,
  mkPackage,
}:

mkPackage (finalAttrs: {
  inherit (sources.libffi) pname version src;
  revision = "2";
  devPackageName = "libffi-dev";
  buildSystem = "autotools";
  isLibrary = true;

  cppflags = [
    "-DPAGE_MAX_SIZE=PAGE_SIZE"
    "-DPAGE_MAX_SHIFT=PAGE_SHIFT"
  ];

  debian.control = {
    Name = "libffi";
    Section = "Development";
    Package = "libffi8";
    Provides = [ "libffi" ];
    Replaces = [ "libffi" ];
  };

  meta = {
    description = "Portable foreign function interface library";
    longDescription = ''
      Provides a portable interface allowing compiled code and interpreters to
      call functions whose signatures are only known at runtime.
    '';
    homepage = "https://sourceware.org/libffi/";
  };
})
