{
  description = "Repository of iOS 6 Debian packages";

  inputs = {
    nix-llvm-ios6.url = "github:aalx0451/nix-llvm-ios6";
    nixpkgs.follows = "nix-llvm-ios6/nixpkgs";
  };

  outputs =
    {
      nixpkgs,
      nix-llvm-ios6,
      ...
    }:
    let
      inherit (nixpkgs) lib;

      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      spec = import ./nix/spec.nix { inherit nix-llvm-ios6; };

      forAllSystems =
        f:
        lib.genAttrs supportedSystems (
          system:
          let
            pkgs = nixpkgs.legacyPackages.${system};
            sdk = import ./nix/sdk.nix {
              inherit lib pkgs;
              baseSdk = nix-llvm-ios6.packages.${system}.ios6-sdk.sdkRoot;
            };
            toolchain = import ./nix/toolchain.nix {
              inherit
                lib
                pkgs
                spec
                nix-llvm-ios6
                sdk
                system
                ;
            };
            mkDeb = import ./nix/deb.nix {
              inherit lib pkgs spec;
            };
            mkPackage = import ./nix/package.nix {
              inherit
                lib
                pkgs
                spec
                sdk
                toolchain
                mkDeb
                ;
            };
            iosPackages = import ./nix/packages.nix {
              inherit
                lib
                pkgs
                spec
                sdk
                toolchain
                mkPackage
                ;
            };

            repoPackages = lib.filterAttrs (_: v: lib.isDerivation v && v ? passthru.deb) iosPackages;
            iosDebs = lib.mapAttrs (_: pkg: pkg.passthru.deb) repoPackages;
            splitDebs = lib.foldl' (
              acc: name:
              let
                pkg = repoPackages.${name};
              in
              acc
              // lib.optionalAttrs (pkg.passthru.libDeb or null != null) {
                "${name}-lib" = pkg.passthru.libDeb;
              }
              // lib.optionalAttrs (pkg.passthru.devDeb or null != null) {
                "${name}-dev" = pkg.passthru.devDeb;
              }
            ) { } (builtins.attrNames repoPackages);
            allDebs = lib.concatMap (pkg: pkg.passthru.debs or [ pkg.passthru.deb ]) (
              lib.attrValues repoPackages
            );
            aptRepo = import ./nix/repo.nix {
              inherit lib pkgs spec;
              debs = allDebs;
              extraFiles = {
                "CydiaIcon.png" = ./assets/CydiaIcon.png;
              };
            };
            pagesScript = pkgs.writeShellApplication {
              name = "publish-pages";
              runtimeInputs = [ pkgs.git ];
              text = ''
                repo_root=$(git rev-parse --show-toplevel)
                tmp_dir=$(mktemp -d)
                trap 'rm -rf "$tmp_dir"' EXIT
                tmp_index="$tmp_dir/index"

                empty_blob=$(git -C "$repo_root" hash-object -w --stdin </dev/null)
                GIT_INDEX_FILE="$tmp_index" git -C "$repo_root" --work-tree="${aptRepo}" add --all -- .
                GIT_INDEX_FILE="$tmp_index" git -C "$repo_root" update-index --add --cacheinfo "100644,$empty_blob,.nojekyll"

                tree=$(GIT_INDEX_FILE="$tmp_index" git -C "$repo_root" write-tree)
                commit=$(git -C "$repo_root" commit-tree "$tree" -m "chore(pages): publish APT repository")
                git -C "$repo_root" update-ref refs/heads/pages "$commit"

                echo "Updated branch 'pages' -> $commit"
              '';
            };
          in
          f {
            inherit
              system
              pkgs
              toolchain
              iosPackages
              repoPackages
              iosDebs
              splitDebs
              aptRepo
              pagesScript
              ;
          }
        );
    in
    {
      lib = {
        inherit spec;
        mkSdk = import ./nix/sdk.nix;
        mkDeb = import ./nix/deb.nix;
        mkPackage = import ./nix/package.nix;
        mkRepo = import ./nix/repo.nix;
      };

      legacyPackages = forAllSystems ({ iosPackages, ... }: iosPackages);

      packages = forAllSystems (
        {
          system,
          repoPackages,
          iosDebs,
          splitDebs,
          aptRepo,
          pagesScript,
          ...
        }:
        iosDebs
        // splitDebs
        // {
          default = aptRepo;
          repo = aptRepo;
          pages = pagesScript;
          llvm-22 = nix-llvm-ios6.packages.${system}.ios6-llvm-deb;
        }
        // lib.mapAttrs' (name: pkg: lib.nameValuePair "${name}-root" pkg) repoPackages
      );

      apps = forAllSystems (
        { pagesScript, ... }:
        {
          pages = {
            type = "app";
            program = lib.getExe pagesScript;
          };
        }
      );

      devShells = forAllSystems (
        { pkgs, toolchain, ... }:
        {
          default = pkgs.mkShellNoCC {
            packages =
              toolchain.crossTools
              ++ (with pkgs; [
                autoconf
                automake
                libtool
                pkg-config
                dpkg
                apt
                git
              ]);

            env = {
              IOS_HOST_TRIPLE = spec.iosHostTriple;
              IOS_ARCH = spec.iosArch;
              IOS_MIN_VERSION = spec.iosMinVersion;
              IOS_SDK_PATH = "${toolchain.sdkRoot}";
              IOS_CMAKE_TOOLCHAIN = "${toolchain.cmakeToolchainC}";
              IOS_CMAKE_TOOLCHAIN_CXX = "${toolchain.cmakeToolchainCxx}";
              CC = toolchain.crossCC;
              CXX = toolchain.crossCXX;
              LD = toolchain.ld;
              AR = "${toolchain.llvmBinDir}/llvm-ar";
              RANLIB = "${toolchain.llvmBinDir}/llvm-ranlib";
              NM = "${toolchain.llvmBinDir}/llvm-nm";
              STRIP = "${toolchain.llvmBinDir}/llvm-strip";
              PREFIX = spec.defaultPrefix;
            };

            shellHook = ''
              echo "iOS 6 cross-toolchain"
              echo "  Target:    $IOS_HOST_TRIPLE"
              echo "  CC:        $CC"
              echo "  CXX:       $CXX"
              echo "  ld64:      $LD"
              echo "  SDK:       $IOS_SDK_PATH"
              echo "  CMake:     $IOS_CMAKE_TOOLCHAIN"
            '';
          };
        }
      );

      checks = forAllSystems ({ aptRepo, iosDebs, ... }: iosDebs // { repo = aptRepo; });

      formatter = forAllSystems ({ pkgs, ... }: pkgs.nixfmt-tree);
    };
}
