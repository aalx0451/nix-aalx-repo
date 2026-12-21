{
  sources,
  mkPackage,
}:

mkPackage (finalAttrs: {
  inherit (sources.libtasn1) pname version src;
  revision = "2";
  devPackageName = "libtasn1-dev";
  buildSystem = "autotools";
  isLibrary = true;

  configureFlags = [
    "--disable-doc"
  ];

  debian.control = {
    Name = "GNU Libtasn1";
    Priority = "optional";
    Section = "Security";
    Package = "libtasn1-6";
    Provides = [ "libtasn1" ];
    Replaces = [ "libtasn1" ];
  };

  meta = {
    description = "ASN.1 library used by GnuTLS";
    longDescription = ''
      Lightweight ASN.1 encoding and decoding library used by GnuTLS. Includes
      asn1Parser, asn1Coding, and asn1Decoding utilities.
    '';
    homepage = "https://www.gnu.org/software/libtasn1/";
  };
})
