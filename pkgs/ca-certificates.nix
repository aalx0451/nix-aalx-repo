{
  sources,
  mkPackage,
  spec,
}:

let
  version = builtins.replaceStrings [ "-" ] [ "" ] sources.ca-certificates.version;
in
mkPackage (finalAttrs: {
  inherit (sources.ca-certificates) pname src;
  inherit version;
  revision = "1";
  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;
  stripMachO = false;
  signMachO = false;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/etc/ssl/certs" "$out${spec.defaultPrefix}/share/ca-certificates/mozilla"
    install -m 0644 "$src" "$out/etc/ssl/certs/ca-certificates.crt"
    install -m 0644 "$src" "$out${spec.defaultPrefix}/share/ca-certificates/mozilla/cacert.pem"
    ln -s certs/ca-certificates.crt "$out/etc/ssl/cert.pem"
    ln -s ca-certificates.crt "$out/etc/ssl/certs/ca-bundle.crt"
    runHook postInstall
  '';

  debian.control = {
    Name = "CA Certificates";
    Section = "Security";
    Priority = "important";
  };

  meta = {
    description = "Common Mozilla root CA certificates bundle";
    longDescription = ''
      Mozilla root CA certificate bundle extracted from NSS and installed under
      /etc/ssl/certs/ca-certificates.crt for TLS clients and libraries.
    '';
    homepage = "https://curl.se/docs/caextract.html";
  };
})
