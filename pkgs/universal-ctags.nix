{
  sources,
  mkPackage,
  hostPkgs,
  libiconv,
  pcre2,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.universal-ctags) pname version src;
  revision = "1";
  buildSystem = "autotools";

  nativeBuildInputs = [
    hostPkgs.autoreconfHook
    hostPkgs.pkg-config
    hostPkgs.perl
    hostPkgs.python3
  ];

  env.CC_FOR_BUILD = "${hostPkgs.stdenv.cc}/bin/cc";

  postPatch = ''
    patchShebangs misc
  '';

  targetDeps = [
    libiconv
    pcre2
  ];
  runtimeDeps = [ pcre2 ];

  configureFlags = [
    "--disable-xml"
    "--disable-json"
    "--disable-yaml"
    "--disable-seccomp"
  ];

  debian.control = {
    Name = "Universal Ctags";
    Priority = "optional";
    Section = "Development";
    Provides = [ "ctags" "exuberant-ctags" ];
  };

  meta = {
    description = "Build tag file indexes of source code definitions";
    longDescription = ''
      Maintained ctags implementation generating index files of language objects
      for editors such as Vim and Emacs, with PCRE2 regex parser support.
    '';
    homepage = "https://ctags.io/";
  };
})
