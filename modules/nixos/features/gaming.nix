# my.gaming.enable: Steam, Gamescope, GameMode, Wine tooling.
{
  config,
  lib,
  pkgs,
  user,
  ...
}:

let
  cfg = config.my.gaming;
in
{
  options.my.gaming.enable = lib.mkEnableOption "Steam, Gamescope, GameMode and Wine tooling";

  config = lib.mkIf cfg.enable {
    programs.gamemode.enable = true;
    users.users.${user.name}.extraGroups = [ "gamemode" ];

    programs.steam = {
      enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
    };
    hardware.steam-hardware.enable = true;

    programs.gamescope = {
      enable = true;
      capSysNice = true;
    };

    environment.systemPackages = with pkgs; [
      vulkan-tools
      wineWow64Packages.stableFull
      mangohud
      goverlay
    ];
  };
}
