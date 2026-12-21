{
  lib,
  sources,
  mkPackage,
  hostPkgs,
  zlib,
  spec,
}:

let
  # nvfetcher captures e.g. "2026/sqlite-autoconf-3550000" -> convert to "3.55.0".
  rawCode = lib.last (lib.splitString "-" sources.sqlite3.version);
  major = builtins.substring 0 1 rawCode;
  minor = toString (lib.toIntBase10 (builtins.substring 1 2 rawCode));
  patch = toString (lib.toIntBase10 (builtins.substring 3 2 rawCode));
  version = "${major}.${minor}.${patch}";
in
mkPackage (finalAttrs: {
  inherit (sources.sqlite3) pname src;
  inherit version;
  revision = "1";
  isPresentInSharedCache = true;

  nativeBuildInputs = [ hostPkgs.tcl ];
  targetDeps = [ zlib ];

  dontAddPrefix = true;
  dontAddDisableDepTrack = true;
  dontDisableStatic = true;
  configureFlags = [
    "--host=${spec.iosHostTriple}"
    "--prefix=${spec.defaultPrefix}"
    "--disable-shared"
    "--enable-static"
  ];
  installFlags = [ "DESTDIR=$(out)" ];

  debian.control = {
    Name = "SQLite";
    Priority = "standard";
    Section = "Data_Storage";
    Provides = "sqlite3-lib";
  };

  meta = {
    description = "Embedded SQL database engine and command-line shell";
    longDescription = ''
      Self-contained, serverless SQL database engine with the interactive sqlite3
      command-line shell.
    '';
    homepage = "https://www.sqlite.org/";
  };
})
