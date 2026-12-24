{
  sources,
  mkPackage,
}:

mkPackage (finalAttrs: {
  inherit (sources.libmd) pname version src;
  revision = "2";
  devPackageName = "libmd-dev";
  buildSystem = "autotools";
  isLibrary = true;

  debian.control = {
    Name = "libmd";
    Priority = "required";
    Section = "Security";
    Package = "libmd0";
    Provides = [ "libmd" ];
    Replaces = [ "libmd" ];
  };

  meta = {
    description = "Message Digest functions from BSD systems";
    longDescription = ''
      Provides BSD message digest functions (MD2, MD4, MD5, RIPEMD160, SHA-1,
      SHA-2) used by dpkg and other portable software.
    '';
    homepage = "https://www.hadrons.org/software/libmd/";
  };
})
