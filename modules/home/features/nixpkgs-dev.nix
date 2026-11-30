# my.nixpkgsDev.enable: tools for contributing packages and reviews to NixOS/nixpkgs.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.nixpkgsDev;
in
{
  options.my.nixpkgsDev.enable = lib.mkEnableOption "Nixpkgs maintainer and contributor tooling";

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      nixpkgs-review # Build & test PRs and reverse dependencies in a sandbox
      nix-update # Bump versions and auto-rewrite fetchFromGitHub hashes
      nix-init # Generate initial package.nix templates from upstream URLs
      nix-prefetch-github # Fetch exact rev + sha256 hashes from GitHub repos
      nurl # Generate fetcher calls (fetchFromGitHub, fetchurl, etc.)
      deadnix # Find unused Nix arguments/bindings before opening a PR
      statix # Lint Nix code for anti-patterns (like `with lib;`)
    ];
  };
}
