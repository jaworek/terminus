{
  description = "Terminus - TRMNL server";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
        inherit (pkgs) lib;
      in
      {
        devShells = {
          default = pkgs.mkShell {
            packages =
              with pkgs;
              [
                ruby_4_0
                bundix

                nodejs_26

                postgresql_18

                imagemagick

                # needed by psych gem (debug → irb → rdoc → psych)
                pkg-config
                libyaml

                overmind
                jemalloc
              ]
              ++ lib.optionals (!stdenv.isDarwin) [
                chromium
              ];

            env = {
              RACK_ENV = "development";
              HANAMI_ENV = "development";
            };

            shellHook = ''
              echo "Terminus development shell"
              echo "Ruby: $(ruby --version)"
              echo "Node: $(node --version)"
              echo ""

              export DATABASE_URL="''${DATABASE_URL:-postgres://localhost/terminus_development}"
              export KEYVALUE_URL="''${KEYVALUE_URL:-redis://localhost:6379/0}"

              export GEM_HOME="$PWD/.bundle/vendor"
              export BUNDLE_PATH="$GEM_HOME"

              echo "Run 'bin/setup' to install gems + npm packages + prepare DB"
              echo "Run 'overmind start -f Procfile.dev' to launch services"
            '';
          };
        };
      }
    );
}
