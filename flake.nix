{
  description = "Atomic CSS-in-JS for React with an optional oxc-powered compile step";

  nixConfig = {
    extra-substituters = [ "https://ryoppippi.cachix.org" ];
    extra-trusted-public-keys = [
      "ryoppippi.cachix.org-1:b2LbtWNvJeL/qb1B6TYOMK+apaCps4SCbzlPRfSQIms="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    nix-vite-plus = {
      url = "github:ryoppippi/nix-vite-plus";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # NOTE(2026-12-04): Keep repo-hooks on its own nixpkgs. Its hk then matches the build on ryoppippi.cachix.org instead of compiling locally.
    repo-hooks.url = "github:x-ryoppippi/repo-hooks.nix";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      imports = [
        inputs.treefmt-nix.flakeModule
        inputs.repo-hooks.flakeModules.default
        ./nix/pnpm.nix
        ./nix/vite-plus.nix
        ./nix/treefmt.nix
        ./nix/repo-hooks.nix
        ./nix/checks.nix
        ./nix/dev-shell.nix
      ];
    };
}
