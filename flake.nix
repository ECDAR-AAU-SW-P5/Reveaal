# Builds the engine.
#
#   nix run .#build        # the whole build, writes target/debug/reveaal
#   nix develop            # a shell for working on it, with cargo and protoc
#
# The protobuf definitions are a submodule. The build fetches it when it is
# missing. In the shell, that is: git submodule update --init
{
  description = "Tools to build Reveaal";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs, ... }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
    in
    {
      # The whole build, for `nix run .#build` from any directory of the repository.
      # Each step runs in the dev shell below, which has the tools.
      packages.x86_64-linux.build = pkgs.writeShellApplication {
        name = "build";
        text = ''
          develop() { nix --extra-experimental-features "nix-command flakes" develop path:${self} --command "$@"; }
          root=$(git rev-parse --show-toplevel)
          cd "$root"

          # Only when it is missing, so a checkout or changes of your own stay as they are.
          if [ ! -e Ecdar-ProtoBuf/.git ]; then
            echo "== Submodule Ecdar-ProtoBuf"
            git submodule update --init Ecdar-ProtoBuf
          fi

          echo "== Engine"
          # Cargo.lock pins the dependencies. It is committed although .gitignore lists it.
          develop cargo build --locked

          echo "Built $root/target/debug/reveaal"
        '';
      };

      # mkShell brings the C compiler that rustc links with.
      devShells.x86_64-linux.default = pkgs.mkShell {
        packages = [
          pkgs.cargo
          pkgs.rustc
          # protoc, which src/build.rs runs on the protobuf definitions
          pkgs.protobuf
        ];
      };
    };
}
