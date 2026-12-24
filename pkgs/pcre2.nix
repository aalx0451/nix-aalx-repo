{
  sources,
  mkPackage,
}:

mkPackage (finalAttrs: {
  inherit (sources.pcre2) pname version src;
  revision = "2";
  buildSystem = "autotools";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libpcre2-8-0";
  libPriority = "required";
  libProvides = [ "pcre2-lib" ];
  libReplaces = [ "pcre2-lib" ];

  configureFlags = [
    "--enable-pcre2-16"
    "--enable-pcre2-32"
    "--enable-unicode"
  ];

  debian.control = {
    Name = "PCRE2";
    Section = "Development";
  };

  meta = {
    description = "Perl-compatible regular expression utilities";
    longDescription = ''
      Includes pcre2grep and pcre2test built against the revised PCRE2 engine.
      The shared runtime libraries live in libpcre2-8-0.
    '';
    homepage = "https://www.pcre.org/";
  };
})
