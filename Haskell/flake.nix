{
  description = "devshell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    systems.url = "github:nix-systems/default";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs = inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } ({ ... }: {
      systems = import inputs.systems;
      perSystem = { pkgs, ... }: 
      let
        haskell-toolchain = pkgs.haskellPackages.ghcWithPackages (pkgs: with pkgs; [
          haskell-language-server
        {% for dep in ghc_packages | split(pat=",") %}  {{ dep | trim }}
        {% endfor %}]);
      in
      {
        devShells.default =
        pkgs.mkShell {
          nativeBuildInputs = with pkgs; [
            haskell-toolchain
          {% for dep in nix_packages | split(pat=",") %}  {{ dep | trim }}
          {% endfor %}];
        };
      };
    });
}
