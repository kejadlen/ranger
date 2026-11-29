{
  description = "ranger: a personal task tracker";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      fenix,
      ...
    }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system} system);
    in
    {
      packages = forAllSystems (
        pkgs: _system: {
          default = pkgs.rustPlatform.buildRustPackage {
            pname = "ranger";
            version = "0.0.0";
            src = self;
            cargoLock.lockFile = ./Cargo.lock;

            nativeBuildInputs = [ pkgs.pkg-config ];
            buildInputs = [ pkgs.sqlite ];

            # build.rs shells out to `git`, which the sandbox doesn't have, so set
            # the version here, in the same date+sha shape as a release.
            env.RANGER_VERSION =
              let
                d = self.lastModifiedDate;
                date = "${builtins.substring 0 4 d}-${builtins.substring 4 2 d}-${builtins.substring 6 2 d}";
              in
              "${date}+${self.shortRev or self.dirtyShortRev or "unknown"}";

            # CI runs the tests, with coverage. The Hegel property tests set up
            # their engine at run time, which the sandbox's lack of network blocks.
            doCheck = false;

            meta = {
              description = "Personal task tracker";
              mainProgram = "ranger";
            };
          };
        }
      );

      devShells = forAllSystems (
        pkgs: system: {
          default = pkgs.mkShell {
            packages = [
              # grcov needs llvm-tools from the same toolchain as rustc, which nixpkgs' rustc doesn't ship.
              (fenix.packages.${system}.stable.withComponents [
                "cargo"
                "clippy"
                "llvm-tools"
                "rust-src"
                "rustc"
                "rustfmt"
              ])
              pkgs.bc
              pkgs.dotslash
              pkgs.entr
              pkgs.fd
              pkgs.jq
              pkgs.sqlite
            ];

            # Match CI: grcov, just, and zizmor come from the DotSlash files in bin/.
            shellHook = ''
              export PATH="$PWD/bin:$PATH"
            '';
          };
        }
      );
    };
}
