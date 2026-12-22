# Shell for building the engine. The protobuf definitions are a submodule:
#
#   git submodule update --init --recursive
#   nix develop -c cargo build
{
  description = "Tools to build Reveaal";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
    in
    {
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
