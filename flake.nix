{
  description = "Secretspec Flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
      };
      pyproject = fromTOML (builtins.readFile ./secretspec-py/pyproject.toml);
    in
    {
      packages.${system} = rec {
        default = pkgs.python3.pkgs.callPackage (./package.nix) {
          self = ./.;
          lib = pkgs.lib;
          pyproject = pyproject;
        };
        secretspec = default;
      };

      devShells.${system}.secretspec = pkgs.mkShell {
        name = "secretspec-dev-shell";
        venvDir = "./.venv";
        buildInputs = with pkgs.python3.pkgs; [
          self.packages.${system}.default
        ];
      };
    };
}
