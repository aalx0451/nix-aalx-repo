{
  sources,
  mkPackage,
}:

mkPackage (finalAttrs: {
  inherit (sources.plotutils) pname version src;
  revision = "2";
  buildSystem = "autotools";
  isLibrary = true;
  splitLib = true;
  libPackageName = "libplot2";
  libProvides = [ "plotutils-lib" ];
  libReplaces = [ "plotutils-lib" ];
  useLibcxx = true;

  configureFlags = [
    "--disable-libplotter"
    "--disable-libxmi"
    "--without-x"
  ];

  cxxflags = [ "-std=c++14" ];

  debian.control = {
    Name = "GNU Plotutils";
    Priority = "standard";
    Section = "Utilities";
  };

  meta = {
    description = "Tools and libraries for 2D plotting";
    longDescription = ''
      GNU utilities (graph, plot, spline, tek2plot) for generating 2D scientific
      plots and vector graphics. Shared libraries live in libplot2.
    '';
    homepage = "https://www.gnu.org/software/plotutils/";
  };
})
