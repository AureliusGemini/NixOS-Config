# Small things every host wants.
{ pkgs, ... }:

{
  programs.git.enable = true;
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
    ];
  };
  environment.systemPackages = with pkgs; [
    vim
    wget
    curl
  ];
}
