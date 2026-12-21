{
  sources,
  mkPackage,
  hostPkgs,
  libffi,
  zlib,
  pcre2,
  gettext,
  libiconv,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.glib) pname version src;
  revision = "2";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libglib2.0-0";
  libProvides = [ "glib-lib" ];
  libReplaces = [ "glib-lib" ];

  postPatch = ''
    patchShebangs tools/
  '';

  nativeBuildInputs = [
    hostPkgs.meson
    hostPkgs.ninja
    hostPkgs.pkg-config
    hostPkgs.python3
  ];
  targetDeps = [
    libffi
    zlib
    pcre2
    gettext
    libiconv
  ];
  runtimeDeps = [
    libffi
    pcre2
  ];

  ldflags = [ "-Wl,-framework,CoreFoundation" ];

  configurePhase = ''
    runHook preConfigure
    cat > cross.ini << EOF
    [binaries]
    c = '$CC'
    cpp = '$CC'
    ar = '$AR'
    strip = '$STRIP'
    pkg-config = '${hostPkgs.pkg-config}/bin/pkg-config'

    [host_machine]
    system = 'darwin'
    cpu_family = 'arm'
    cpu = 'armv7'
    endian = 'little'
    EOF
    meson setup build \
      --cross-file=cross.ini \
      --prefix=${spec.defaultPrefix} \
      --buildtype=release \
      -Dtests=false \
      -Dintrospection=disabled \
      -Dlibmount=disabled \
      -Dselinux=disabled \
      -Dman-pages=disabled
    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild
    ninja -C build -j"$NIX_BUILD_CORES"
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    DESTDIR="$out" ninja -C build install
    runHook postInstall
  '';

  debian.control = {
    Name = "GLib";
    Section = "Development";
  };

  meta = {
    description = "Low-level core library for C applications";
    longDescription = ''
      Portable C utility library providing data structures, event loops, threads,
      and object system foundations (GObject, GModule).
    '';
    homepage = "https://gitlab.gnome.org/GNOME/glib";
  };
})
