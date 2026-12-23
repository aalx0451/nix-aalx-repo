{
  sources,
  mkPackage,
  writeTextDir,
  symlinkJoin,
  spec,
}:

let
  compatHeaders = symlinkJoin {
    name = "power-management-compat-headers";
    paths = [
      (writeTextDir "IOKit/pwr_mgt/IOPMLib.h" ''
        #ifndef _IOKIT_PWR_MGT_IOPMLIB_H_
        #define _IOKIT_PWR_MGT_IOPMLIB_H_
        #include <CoreFoundation/CoreFoundation.h>
        #include <mach/kern_return.h>
        #include <stdint.h>
        typedef kern_return_t IOReturn;
        #define kIOReturnSuccess KERN_SUCCESS
        typedef uint32_t IOPMAssertionID;
        typedef uint32_t IOPMAssertionLevel;
        #define kIOPMAssertionTypePreventUserIdleSystemSleep CFSTR("PreventUserIdleSystemSleep")
        #define kIOPMAssertionTypePreventUserIdleDisplaySleep CFSTR("PreventUserIdleDisplaySleep")
        #define kIOPMAssertionTypePreventSystemSleep CFSTR("PreventSystemSleep")
        #define kIOPMAssertionUserIsActive CFSTR("UserIsActive")
        #define kIOPMAssertionTimeoutActionRelease CFSTR("TimeoutActionRelease")
        #ifdef __cplusplus
        extern "C" {
        #endif
        IOReturn IOPMAssertionCreateWithDescription(
          CFStringRef AssertionType,
          CFStringRef Name,
          CFStringRef Details,
          CFStringRef HumanReadableReason,
          CFStringRef LocalizationBundlePath,
          CFTimeInterval Timeout,
          CFStringRef TimeoutAction,
          IOPMAssertionID *AssertionID);
        #ifdef __cplusplus
        }
        #endif
        #endif
      '')
      (writeTextDir "IOKit/pwr_mgt/IOPMLibPrivate.h" ''
        #ifndef _IOKIT_PWR_MGT_IOPMLIBPRIVATE_H_
        #define _IOKIT_PWR_MGT_IOPMLIBPRIVATE_H_
        #include <IOKit/pwr_mgt/IOPMLib.h>
        #endif
      '')
    ];
  };
in
mkPackage (finalAttrs: {
  inherit (sources.power-management) pname version src;
  revision = "1";
  dontConfigure = true;

  postPatch = ''
    substituteInPlace caffeinate/caffeinate.c \
      --replace-fail '#include <unistd.h>' $'#include <unistd.h>\n#include <sys/wait.h>'
  '';

  buildPhase = ''
    runHook preBuild
    mkdir -p build
    $CC $CFLAGS -I${compatHeaders} \
      -o build/caffeinate caffeinate/caffeinate.c \
      -framework CoreFoundation -framework IOKit $LDFLAGS
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out${spec.defaultPrefix}/bin" "$out${spec.defaultPrefix}/share/man/man8"
    install -m 0755 build/caffeinate "$out${spec.defaultPrefix}/bin/caffeinate"
    install -m 0644 caffeinate/caffeinate.8 "$out${spec.defaultPrefix}/share/man/man8/caffeinate.8"
    runHook postInstall
  '';

  debian.control = {
    Name = "PowerManagement";
    Section = "Utilities";
    Priority = "optional";
    Provides = [ "caffeinate" ];
  };

  meta = {
    description = "Apple power management utilities (caffeinate)";
    longDescription = ''
      Apple PowerManagement CLI toolset providing caffeinate to hold IOKit power
      assertions and prevent system or display sleep during commands.
    '';
    homepage = "https://github.com/apple-oss-distributions/PowerManagement";
  };
})
