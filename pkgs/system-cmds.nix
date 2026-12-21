{
  sources,
  mkPackage,
  writeTextDir,
  symlinkJoin,
  openpam,
  spec,
}:

let
  compatHeaders = symlinkJoin {
    name = "system-cmds-compat-headers";
    paths = [
      (writeTextDir "sys/reboot.h" ''
        #ifndef _SYS_REBOOT_H_
        #define _SYS_REBOOT_H_
        #define RB_AUTOBOOT  0
        #define RB_ASKNAME   0x01
        #define RB_SINGLE    0x02
        #define RB_NOSYNC    0x04
        #define RB_HALT      0x08
        #define RB_INITNAME  0x10
        #define RB_DFLTROOT  0x20
        #define RB_KDB       0x40
        #define RB_DUMP      0x80
        #define RB_POWEROFF  0x4000
        #define RB_QUICK     0x400
        #define RB_UPSDELAY  0x1000
        int reboot(int howto);
        #endif
      '')
      (writeTextDir "reboot2.h" ''
        #ifndef _REBOOT2_H_
        #define _REBOOT2_H_
        #include <stdint.h>
        const char *reboot2(uint64_t howto);
        #endif
      '')
      (writeTextDir "IOKit/pwr_mgt/IOPMLibPrivate.h" ''
        #ifndef _IOKIT_PWR_MGT_IOPMLIBPRIVATE_H_
        #define _IOKIT_PWR_MGT_IOPMLIBPRIVATE_H_
        #include <mach/clock_types.h>
        #include <mach/kern_return.h>
        #include <mach/port.h>
        typedef kern_return_t IOReturn;
        #define kIOReturnSuccess KERN_SUCCESS
        #define kIOPMBatteryPowerKey "Battery Power"
        extern const mach_port_t kIOMasterPortDefault;
        extern IOReturn IOKitWaitQuiet(mach_port_t masterPort, mach_timespec_t *waitTime);
        #endif
      '')
      (writeTextDir "IOKit/ps/IOPowerSources.h" ''
        #ifndef _IOKIT_PS_IOPOWERSOURCES_H_
        #define _IOKIT_PS_IOPOWERSOURCES_H_
        #include <CoreFoundation/CoreFoundation.h>
        extern CFTypeRef IOPSCopyPowerSourcesInfo(void);
        #endif
      '')
      (writeTextDir "IOKit/ps/IOPowerSourcesPrivate.h" ''
        #ifndef _IOKIT_PS_IOPOWERSOURCESPRIVATE_H_
        #define _IOKIT_PS_IOPOWERSOURCESPRIVATE_H_
        #include <CoreFoundation/CoreFoundation.h>
        extern CFBooleanRef IOPSPowerSourceSupported(CFTypeRef blob, CFStringRef psType);
        #endif
      '')
      (writeTextDir "default_pager/default_pager_types.h" ''
        #ifndef _MACH_DEFAULT_PAGER_TYPES_H_
        #define _MACH_DEFAULT_PAGER_TYPES_H_
        #include <mach/mach_types.h>
        #include <mach/machine/vm_types.h>
        #include <mach/memory_object_types.h>
        #define HI_WAT_ALERT                  0x01
        #define LO_WAT_ALERT                  0x02
        #define SWAP_ENCRYPT_ON               0x04
        #define SWAP_ENCRYPT_OFF              0x08
        #define SWAP_COMPACT_DISABLE          0x10
        #define SWAP_COMPACT_ENABLE           0x20
        #define PROC_RESUME                   0x40
        #define SWAP_FILE_CREATION_ERROR      0x80
        #define USE_EMERGENCY_SWAP_FILE_FIRST 0x100
        #endif
      '')
      (writeTextDir "default_pager_alerts_server.h" ''
        #ifndef _DEFAULT_PAGER_ALERTS_SERVER_H_
        #define _DEFAULT_PAGER_ALERTS_SERVER_H_
        #include <mach/mach.h>
        #include <mach/mig.h>
        #include <mach/mig_errors.h>
        #include <mach/ndr.h>
        #pragma pack(push, 4)
        typedef struct {
          mach_msg_header_t Head;
          NDR_record_t NDR;
          int flags;
        } __Request__default_pager_space_alert_t;
        #pragma pack(pop)
        extern kern_return_t default_pager_space_alert(mach_port_t alert_port, int flags);
        static inline boolean_t default_pager_alerts_server(
            mach_msg_header_t *InHeadP, mach_msg_header_t *OutHeadP) {
          mig_reply_error_t *OutP = (mig_reply_error_t *)OutHeadP;
          OutP->Head.msgh_bits = MACH_MSGH_BITS(MACH_MSGH_BITS_REMOTE(InHeadP->msgh_bits), 0);
          OutP->Head.msgh_remote_port = InHeadP->msgh_remote_port;
          OutP->Head.msgh_size = (mach_msg_size_t)sizeof(mig_reply_error_t);
          OutP->Head.msgh_local_port = MACH_PORT_NULL;
          OutP->Head.msgh_id = InHeadP->msgh_id + 100;
          OutP->NDR = NDR_record;
          if (InHeadP->msgh_id != 2295) {
            OutP->RetCode = MIG_BAD_ID;
            return FALSE;
          }
          if (InHeadP->msgh_size < (mach_msg_size_t)sizeof(__Request__default_pager_space_alert_t)) {
            OutP->RetCode = MIG_BAD_ARGUMENTS;
            return TRUE;
          }
          __Request__default_pager_space_alert_t *InP =
              (__Request__default_pager_space_alert_t *)InHeadP;
          default_pager_space_alert(InP->Head.msgh_local_port, InP->flags);
          OutP->RetCode = MIG_NO_REPLY;
          return TRUE;
        }
        #endif
      '')
      (writeTextDir "backing_store_alerts.h" ''
        #ifndef _BACKING_STORE_ALERTS_H_
        #define _BACKING_STORE_ALERTS_H_
        #include <mach/mach.h>
        #include <mach/ndr.h>
        #pragma pack(push, 4)
        typedef struct {
          mach_msg_header_t Head;
          NDR_record_t NDR;
          int flags;
        } __Request__backing_store_alert_t;
        #pragma pack(pop)
        static inline kern_return_t backing_store_alert(mach_port_t alert_port, int flags) {
          __Request__backing_store_alert_t Mess;
          Mess.Head.msgh_bits = MACH_MSGH_BITS(MACH_MSG_TYPE_COPY_SEND, 0);
          Mess.Head.msgh_remote_port = alert_port;
          Mess.Head.msgh_local_port = MACH_PORT_NULL;
          Mess.Head.msgh_reserved = 0;
          Mess.Head.msgh_id = 1000;
          Mess.NDR = NDR_record;
          Mess.flags = flags;
          return mach_msg(&Mess.Head, MACH_SEND_MSG | MACH_MSG_OPTION_NONE,
                          (mach_msg_size_t)sizeof(Mess), 0, MACH_PORT_NULL,
                          MACH_MSG_TIMEOUT_NONE, MACH_PORT_NULL);
        }
        #endif
      '')
      (writeTextDir "backing_store_triggers_server.h" ''
        #ifndef _BACKING_STORE_TRIGGERS_SERVER_H_
        #define _BACKING_STORE_TRIGGERS_SERVER_H_
        #include <mach/mach.h>
        #include <mach/mig.h>
        #include <mach/mig_errors.h>
        #include <mach/ndr.h>
        #pragma pack(push, 4)
        typedef struct {
          mach_msg_header_t Head;
          mach_msg_body_t msgh_body;
          mach_msg_port_descriptor_t trigger_port;
          NDR_record_t NDR;
          int hi_wat;
          int flags;
        } __Request__backing_store_triggers_t;
        #pragma pack(pop)
        extern kern_return_t backing_store_triggers(
            mach_port_t dynamic_pager, int hi_wat, int flags, mach_port_t trigger_port);
        static inline boolean_t backing_store_triggers_server(
            mach_msg_header_t *InHeadP, mach_msg_header_t *OutHeadP) {
          mig_reply_error_t *OutP = (mig_reply_error_t *)OutHeadP;
          OutP->Head.msgh_bits = MACH_MSGH_BITS(MACH_MSGH_BITS_REMOTE(InHeadP->msgh_bits), 0);
          OutP->Head.msgh_remote_port = InHeadP->msgh_remote_port;
          OutP->Head.msgh_size = (mach_msg_size_t)sizeof(mig_reply_error_t);
          OutP->Head.msgh_local_port = MACH_PORT_NULL;
          OutP->Head.msgh_id = InHeadP->msgh_id + 100;
          OutP->NDR = NDR_record;
          if (InHeadP->msgh_id != 1200) {
            OutP->RetCode = MIG_BAD_ID;
            return FALSE;
          }
          if (!(InHeadP->msgh_bits & MACH_MSGH_BITS_COMPLEX) ||
              InHeadP->msgh_size < (mach_msg_size_t)sizeof(__Request__backing_store_triggers_t)) {
            OutP->RetCode = MIG_BAD_ARGUMENTS;
            return TRUE;
          }
          __Request__backing_store_triggers_t *InP =
              (__Request__backing_store_triggers_t *)InHeadP;
          backing_store_triggers(InP->Head.msgh_local_port,
                                 InP->hi_wat, InP->flags, InP->trigger_port.name);
          OutP->RetCode = MIG_NO_REPLY;
          return TRUE;
        }
        #endif
      '')
      (writeTextDir "tzfile.h" ''
        #ifndef _TZFILE_H_
        #define _TZFILE_H_
        #ifndef TZDIR
        #define TZDIR "/var/db/timezone/zoneinfo"
        #endif
        #ifndef TZDEFAULT
        #define TZDEFAULT "/var/db/timezone/localtime"
        #endif
        #define TZDEFRULES "posixrules"
        #define TZ_MAGIC "TZif"
        struct tzhead {
          char tzh_magic[4];
          char tzh_version[1];
          char tzh_reserved[15];
          char tzh_ttisgmtcnt[4];
          char tzh_ttisstdcnt[4];
          char tzh_leapcnt[4];
          char tzh_timecnt[4];
          char tzh_typecnt[4];
          char tzh_charcnt[4];
        };
        #define TZ_MAX_TIMES 1200
        #define TZ_MAX_TYPES 256
        #define TZ_MAX_CHARS 50
        #define TZ_MAX_LEAPS 50
        #define SECSPERMIN 60
        #define MINSPERHOUR 60
        #define HOURSPERDAY 24
        #define DAYSPERWEEK 7
        #define DAYSPERNYEAR 365
        #define DAYSPERLYEAR 366
        #define SECSPERHOUR (SECSPERMIN * MINSPERHOUR)
        #define SECSPERDAY ((long)SECSPERHOUR * HOURSPERDAY)
        #define MONSPERYEAR 12
        #define TM_SUNDAY 0
        #define TM_MONDAY 1
        #define TM_TUESDAY 2
        #define TM_WEDNESDAY 3
        #define TM_THURSDAY 4
        #define TM_FRIDAY 5
        #define TM_SATURDAY 6
        #define TM_JANUARY 0
        #define TM_FEBRUARY 1
        #define TM_MARCH 2
        #define TM_APRIL 3
        #define TM_MAY 4
        #define TM_JUNE 5
        #define TM_JULY 6
        #define TM_AUGUST 7
        #define TM_SEPTEMBER 8
        #define TM_OCTOBER 9
        #define TM_NOVEMBER 10
        #define TM_DECEMBER 11
        #define TM_YEAR_BASE 1900
        #define EPOCH_YEAR 1970
        #define EPOCH_WDAY TM_THURSDAY
        #define isleap(y) (((y) % 4) == 0 && (((y) % 100) != 0 || ((y) % 400) == 0))
        #define isleap_sum(a, b) isleap((a) % 400 + (b) % 400)
        #endif
      '')
    ];
  };
in
mkPackage (finalAttrs: {
  inherit (sources.system-cmds) pname version src;
  revision = "15";
  dontConfigure = true;

  targetDeps = [ openpam ];
  runtimeDeps = [ openpam ];

  postPatch = ''
    for gperf in getconf.tproj/*.gperf; do
      LC_ALL=C awk -f getconf.tproj/fake-gperf.awk < "$gperf" > "getconf.tproj/$(basename "$gperf" .gperf).c"
    done
    rm -f passwd.tproj/od_passwd.c passwd.tproj/nis_passwd.c

    substituteInPlace getty.tproj/main.c \
      --replace-fail '#include <libutil.h>' '#include <util.h>' \
      --replace-fail 'getline' 'getty_getline'
    substituteInPlace login.tproj/login.c \
      --replace-fail '#include <tzfile.h>' '/* ios6: tzfile.h unused */' \
      --replace-fail '<pam/pam_appl.h>' '<security/pam_appl.h>' \
      --replace-fail '<pam/pam_misc.h>' '<security/openpam.h>' \
      --replace-fail '#include <servers/bootstrap.h>' '/* ios6: no servers/bootstrap.h */' \
      --replace-fail 'misc_conv' 'openpam_ttyconv' \
      --replace-fail $'\t/* Re-enable crash reporter */\n\tdo {' $'\t/* Re-enable crash reporter */\n#if 0\n\tdo {' \
      --replace-fail $'\t} while (0);\n\n\tif (fflag && *argv) {' $'\t} while (0);\n#endif\n\n\tif (fflag && *argv) {'
    substituteInPlace passwd.tproj/file_passwd.c \
      --replace-fail '#include <pwd.h>' $'#include <pwd.h>\n#include <signal.h>' \
      --replace-fail 'getline' 'passwd_getline'
    substituteInPlace sysctl.tproj/sysctl.c \
      --replace-fail '#include <sys/gmon.h>' $'#define GPROF_STATE 0\n#define GMON_PROF_OFF 0'
    substituteInPlace reboot.tproj/reboot.c \
      --replace-fail '#include <servers/bootstrap.h>' '/* ios6: no servers/bootstrap.h */'
    substituteInPlace dynamic_pager.tproj/dynamic_pager.c \
      --replace-fail '#include <sys/gmon.h>' '/* ios6: no sys/gmon.h */' \
      --replace-fail 'macx_swapon(subfile,' 'macx_swapon((uint64_t)(uintptr_t)subfile,' \
      --replace-fail 'macx_swapoff(subfile,' 'macx_swapoff((uint64_t)(uintptr_t)subfile,'
  '';

  buildPhase = ''
    runHook preBuild
    mkdir -p build
    failed=""

    build_tproj() {
      local name="$1"
      shift
      echo "Building $name..."
      if ! $CC $CFLAGS -D'__FBSDID(x)=' -DTARGET_OS_EMBEDDED=1 -I${compatHeaders} -I"''${name}.tproj" "$@" -o "build/$name" $LDFLAGS; then
        echo "FAILED_TPROJ: $name" >&2
        failed="$failed $name"
      fi
    }

    # /usr/bin (chpass requires macOS OpenDirectory.framework + FreeBSD libutil)
    build_tproj arch arch.tproj/arch.m -framework CoreFoundation -framework Foundation -lobjc
    build_tproj getconf getconf.tproj/*.c
    build_tproj getty getty.tproj/*.c
    build_tproj hostinfo hostinfo.tproj/*.c
    build_tproj login login.tproj/login.c login.tproj/klogin.c -DUSE_PAM=1 -I${openpam}${spec.defaultPrefix}/include -L${openpam}${spec.defaultPrefix}/lib -lpam
    build_tproj passwd passwd.tproj/passwd.c passwd.tproj/file_passwd.c passwd.tproj/stringops.c

    # /usr/sbin (iostat requires private IOKit/storage headers absent from iPhoneOS6.1.sdk)
    build_tproj ac ac.tproj/*.c
    build_tproj accton accton.tproj/*.c
    build_tproj mkfile mkfile.tproj/*.c
    build_tproj pwd_mkdb pwd_mkdb.tproj/*.c -D_PW_NAME_LEN=MAXLOGNAME -D'_PW_YPTOKEN="__YP!"'
    build_tproj sysctl sysctl.tproj/sysctl.c
    build_tproj vifs vifs.tproj/*.c
    build_tproj vipw vipw.tproj/*.c
    build_tproj zdump zdump.tproj/*.c -Izic.tproj
    build_tproj zic zic.tproj/*.c -DTZDIR='"/var/db/timezone/zoneinfo"' -DTZDEFAULT='"/var/db/timezone/localtime"'
    if [ -d update.tproj ]; then
      build_tproj update update.tproj/*.c
    fi

    # /sbin
    build_tproj dmesg dmesg.tproj/*.c
    build_tproj dynamic_pager dynamic_pager.tproj/dynamic_pager.c -framework CoreFoundation -framework IOKit
    build_tproj reboot reboot.tproj/*.c

    if [ -n "$failed" ]; then
      echo "Failed tprojs:$failed" >&2
      exit 1
    fi
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/sbin" \
             "$out/etc/pam.d" \
             "$out${spec.defaultPrefix}/bin" \
             "$out${spec.defaultPrefix}/sbin" \
             "$out${spec.defaultPrefix}/share/man/man1" \
             "$out${spec.defaultPrefix}/share/man/man5" \
             "$out${spec.defaultPrefix}/share/man/man8"

    # /usr/bin (skipping /bin/sync which is owned by coreutils)
    install -m 0755 build/arch build/getconf build/getty build/hostinfo build/login build/passwd "$out${spec.defaultPrefix}/bin/"
    install -m 0755 pagesize.tproj/pagesize.sh "$out${spec.defaultPrefix}/bin/pagesize"

    # /usr/sbin
    for bin in ac accton mkfile pwd_mkdb sysctl vifs vipw zdump zic; do
      install -m 0755 "build/$bin" "$out${spec.defaultPrefix}/sbin/$bin"
    done
    if [ -f build/update ]; then
      install -m 0755 build/update "$out${spec.defaultPrefix}/sbin/update"
    fi

    # /sbin
    for bin in dmesg dynamic_pager reboot; do
      install -m 0755 "build/$bin" "$out/sbin/$bin"
    done
    install -m 0755 nologin.tproj/nologin.sh "$out/sbin/nologin"
    ln -s reboot "$out/sbin/halt"

    cat > "$out/etc/pam.d/login" <<'EOF'
    # login: auth account password session
    auth       required       pam_unix.so try_first_pass
    account    required       pam_unix.so
    password   required       pam_unix.so
    session    required       pam_unix.so
    EOF
    chmod 0644 "$out/etc/pam.d/login"

    for dir in *.tproj; do
      for m in "$dir"/*.1; do [ -f "$m" ] && install -m 0644 "$m" "$out${spec.defaultPrefix}/share/man/man1/"; done
      for m in "$dir"/*.5; do [ -f "$m" ] && install -m 0644 "$m" "$out${spec.defaultPrefix}/share/man/man5/"; done
      for m in "$dir"/*.8; do [ -f "$m" ] && install -m 0644 "$m" "$out${spec.defaultPrefix}/share/man/man8/"; done
    done
    runHook postInstall
  '';

  debian = {
    control = {
      Name = "System Commands";
      Priority = "required";
      Section = "Administration";
      Replaces = [ "pam (<= 32.1-4)" ];
    };
    conffiles = [
      "/etc/pam.d/login"
    ];
    scripts.postinst = ''
      #!/bin/sh
      set -e
      chmod 4755 ${spec.defaultPrefix}/bin/login ${spec.defaultPrefix}/bin/passwd || true
    '';
  };

  meta = {
    description = "Apple system administration utilities";
    longDescription = ''
      Selected utilities from Apple's system_cmds distribution: arch, dmesg,
      dynamic_pager, getconf, getty, hostinfo, login, passwd, reboot, sysctl.
    '';
    homepage = "https://github.com/apple-oss-distributions/system_cmds";
  };
})
