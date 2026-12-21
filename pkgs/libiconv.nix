{
  sources,
  mkPackage,
}:

mkPackage (finalAttrs: {
  inherit (sources.libiconv) pname version src;
  revision = "2";
  buildSystem = "autotools";
  isPresentInSharedCache = true;

  dontDisableStatic = true;
  configureFlags = [
    "--enable-static"
    "--disable-shared"
    "--enable-extra-encodings"
  ];

  debian.control = {
    Name = "GNU libiconv";
    Section = "Development";
  };

  meta = {
    description = "Character encoding conversion library and utility";
    longDescription = ''
      GNU library and iconv command-line tool for converting text between legacy
      and Unicode character encodings.
    '';
    homepage = "https://www.gnu.org/software/libiconv/";
  };
})
