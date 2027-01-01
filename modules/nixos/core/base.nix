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
    hunspell
    hunspellDicts.en_US
    hunspellDicts.id_ID
  ];

  environment.sessionVariables = {
    DICPATH = "/run/current-system/sw/share/hunspell";
  };

}
