{
  mkPackage,
  writeText,
  spec,
}:

let
  swVersSrc = writeText "sw_vers.c" ''
    /*
     * Copyright (c) 2005 Finlay Dobbie
     * All rights reserved.
     * BSD 3-Clause License.
     */
    #include <CoreFoundation/CoreFoundation.h>
    #include <stdio.h>
    #include <stdlib.h>
    #include <string.h>

    extern CFDictionaryRef _CFCopySystemVersionDictionary(void);

    static void usage(const char *progname) {
      fprintf(stderr, "Usage: %s [-productName|-productVersion|-buildVersion]\n", progname);
      exit(1);
    }

    int main(int argc, char *argv[]) {
      CFDictionaryRef dict = _CFCopySystemVersionDictionary();
      if (dict == NULL) {
        return 1;
      }

      CFStringRef str = NULL;
      if (argc == 2) {
        if (strcmp(argv[1], "-productName") == 0) {
          str = (CFStringRef)CFDictionaryGetValue(dict, CFSTR("ProductName"));
        } else if (strcmp(argv[1], "-productVersion") == 0) {
          str = (CFStringRef)CFDictionaryGetValue(dict, CFSTR("ProductVersion"));
        } else if (strcmp(argv[1], "-buildVersion") == 0) {
          str = (CFStringRef)CFDictionaryGetValue(dict, CFSTR("ProductBuildVersion"));
        } else {
          usage(argv[0]);
        }
        if (str != NULL) {
          CFRetain(str);
        }
      } else if (argc == 1) {
        str = CFStringCreateWithFormat(
            NULL, NULL,
            CFSTR("ProductName:\t%@\nProductVersion:\t%@\nBuildVersion:\t%@"),
            CFDictionaryGetValue(dict, CFSTR("ProductName")),
            CFDictionaryGetValue(dict, CFSTR("ProductVersion")),
            CFDictionaryGetValue(dict, CFSTR("ProductBuildVersion")));
      } else {
        usage(argv[0]);
      }

      if (str == NULL) {
        CFRelease(dict);
        return 1;
      }

      char cstr[256];
      if (!CFStringGetCString(str, cstr, sizeof(cstr), kCFStringEncodingUTF8)) {
        CFRelease(str);
        CFRelease(dict);
        return 1;
      }

      printf("%s\n", cstr);
      CFRelease(str);
      CFRelease(dict);
      return 0;
    }
  '';
in
mkPackage {
  pname = "darwintools";
  version = "1.0";
  revision = "1";
  dontUnpack = true;
  dontConfigure = true;

  ldflags = [
    "-framework"
    "CoreFoundation"
  ];

  buildPhase = ''
    runHook preBuild
    $CC $CFLAGS ${swVersSrc} -o sw_vers $LDFLAGS
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out${spec.defaultPrefix}/bin"
    install -m 0755 sw_vers "$out${spec.defaultPrefix}/bin/sw_vers"
    runHook postInstall
  '';

  debian.control = {
    Name = "Darwin Tools";
    Priority = "required";
    Section = "Administration";
  };

  meta = {
    description = "Darwin system version utility (sw_vers)";
    longDescription = ''
      Provides sw_vers to print Darwin/iOS product name, version, and build
      identifier.
    '';
  };
}
