{
  sources,
  mkPackage,
  hostPkgs,
  spec,
}:

mkPackage (finalAttrs: {
  inherit (sources.perl) pname version src;
  revision = "2";
  isLibrary = true;

  cflags = [
    "-fno-strict-aliasing"
    "-fwrapv"
  ];

  nativeBuildInputs = [ hostPkgs.binutils-unwrapped ];

  postUnpack = ''
    tar -xzf "${sources.perl-cross.src}" --strip-components=1 -C "$sourceRoot"
  '';

  configurePhase = ''
    runHook preConfigure
    export PATH="${hostPkgs.binutils-unwrapped}/bin:$PATH"
    mkdir -p "$TMPDIR/bin"
    ln -sf "${hostPkgs.binutils-unwrapped}/bin/readelf" "$TMPDIR/bin/${spec.cctoolsTarget}-readelf"
    ln -sf "${hostPkgs.binutils-unwrapped}/bin/objdump" "$TMPDIR/bin/${spec.cctoolsTarget}-objdump"
    export PATH="$TMPDIR/bin:$PATH"
    ./configure \
      --prefix=${spec.defaultPrefix} \
      --target=${spec.cctoolsTarget} \
      --build=x86_64-pc-linux-gnu \
      --host-cc="${hostPkgs.stdenv.cc}/bin/cc" \
      --cc="$CC" \
      --ar="$AR" \
      --ranlib="$RANLIB" \
      -Dccflags="$CFLAGS $CPPFLAGS" \
      -Dldflags="$LDFLAGS" \
      -Dcharsize=1 \
      -Dshortsize=2 \
      -Dintsize=4 \
      -Dlongsize=4 \
      -Dlonglongsize=8 \
      -Dptrsize=4 \
      -Ddoublesize=8 \
      -Dlongdblsize=8 \
      -Dbyteorder=1234 \
      -Duse64bitint=undef \
      -Duse64bitall=undef \
      -Dd_nv_preserves_uv=define \
      -Dnv_preserves_uv_bits=32 \
      -Dalignbytes=4 \
      -Dsizesize=4 \
      -Dsizesizesize=4 \
      -Dssizesize=4 \
      -Duidsize=4 \
      -Dgidsize=4 \
      -Doffsize=8 \
      -Dlseeksize=8 \
      -Dlseeksizesize=8 \
      -Dtimesize=4 \
      -Dclocksize=4 \
      -Dpidsize=4 \
      -Dfpossize=8 \
      -Divsize=4 \
      -Duvsize=4 \
      -Dnvsize=8 \
      -Dselecttype='fd_set *' \
      -Dsocklen_t=socklen_t \
      -Dsize_t=size_t \
      -Dssize_t=ssize_t \
      -Duid_t=uid_t \
      -Dgid_t=gid_t \
      -Doff_t=off_t \
      -Dtime_t=time_t \
      -Dclock_t=clock_t \
      -Dpid_t=pid_t \
      -Dfpos_t=fpos_t \
      -Dd_nanosleep=undef \
      -Dosname=darwin \
      -Darchname=arm-darwin \
      -Dmyuname=darwin \
      -Dsysroot="$IOS_SDK_PATH" \
      -Dlddlflags="-bundle -Wl,-undefined,dynamic_lookup"
    substituteInPlace ext/Errno/Errno_pm.PL \
      --replace-fail 'my @file;' 'my @file = ("$ENV{IOS_SDK_PATH}/usr/include/sys/errno.h");'
    sed -i 's/^# \([A-Z_][A-Z0-9_]*\)/#undef \1/' config.h
    sed -i 's/-Wl,-E//g' config.sh Makefile 2>/dev/null || true
    runHook postConfigure
  '';

  installFlags = [ "DESTDIR=$(out)" ];

  # perl installs XS .so modules read-only (0555), which blocks strip/ldid.
  postInstall = ''
    chmod -R u+w "$out"
  '';

  debian.control = {
    Name = "Perl";
    Priority = "standard";
    Section = "Scripting";
  };

  meta = {
    description = "General-purpose scripting language";
    longDescription = ''
      Practical Extraction and Report Language runtime and standard library,
      required by dpkg scripts, autoconf, automake, and localedef.
    '';
    homepage = "https://www.perl.org/";
  };
})
