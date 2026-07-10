{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    htmnix.url = "github:BenRaz123/HTMNix";
    nixtml = {
      url = "github:arnarg/nixtml";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs =
    inputs@{
      self,
      flake-utils,
      nixpkgs,
      nixtml,
      treefmt-nix,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
        inherit (pkgs) lib;
        treefmtEval = treefmt-nix.lib.evalModule pkgs ./treefmt.nix;
      in
      {
        packages.default = nixtml.lib.mkWebsite {
          inherit pkgs;

          name = "benraz-website";
          baseURL = "https://benraz.dev";
          metadata = {
            lang = "en";
            title = "Ben Raz";
            description = "Ben Raz Personal Website";
          };

          content.dir = ./content;

          imports = [
            (import ./layouts.nix { inherit inputs; })
          ];
        };
        apps.serve = {
          type = "app";
          program = lib.getExe (
            pkgs.writeShellApplication {
              name = "serve";
              runtimeInputs = with pkgs; [
                live-server
                util-linux # getopt(1)
              ];
              runtimeEnv = {
                DIR = self.packages.${system}.default.outPath;
                DEFAULT_PORT = 8080;
                DEFAULT_ADDR = "0.0.0.0";
              };
              text = ''
                PROG="$0"

                port="$DEFAULT_PORT"
                addr="$DEFAULT_ADDR"

                if ! opts=$(getopt -o hp:a: --long help,port:,address: -- "$@"); then
                    echo "error: invalid option" >&2
                    echo "usage: $PROG [-h|--help] [-p|--port PORT] [-a|--address ADDRESS]" >&2
                    exit 1
                fi

                eval set -- "$opts"

                while true; do
                    case "$1" in
                        -h|--help)
                            echo "usage: $PROG [-h|--help] [-p|--port PORT] [-a|--address ADDRESS]"
                            exit 0
                            ;;
                        -p|--port)
                            port="$2"
                            shift 2
                            ;;
                        -a|--address)
                            addr="$2"
                            shift 2
                            ;;
                        --)
                            shift
                            break
                            ;;
                        *)
                            echo "internal error" >&2
                            exit 1
                            ;;
                    esac
                done

                live-server --host "$addr" --port "$port" "$DIR"
              '';
            }
          );
        };
        formatter = treefmtEval.config.build.wrapper;
        checks.validHTML = pkgs.runCommand "check validity" { } ''
          shopt -s extglob
          ${lib.getExe pkgs.validator-nu} ${self.packages.${system}.default}/!(sitemap.xml)
          if [ "$?" -ne 0 ]; then
            exit 1
          fi
          touch $out
        '';
        checks.formatting = treefmtEval.config.build.check self;
      }
    );
}
