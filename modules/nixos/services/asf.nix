# my.asf.enable: ArchiSteamFarm container (web UI on localhost:1242).
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.asf;

  freePackages = pkgs.fetchzip {
    url = "https://github.com/Citrinate/FreePackages/releases/latest/download/FreePackages.zip";
    hash = "sha256-TQ7hDbwzNbTxMi/wx5iOg4+otbybyzPLD0zRxbAKixI=";
    stripRoot = false;
  };
in
{
  options.my.asf.enable = lib.mkEnableOption "ArchiSteamFarm container";

  config = lib.mkIf cfg.enable {
    my.podman.enable = lib.mkDefault true;

    virtualisation.oci-containers.containers.asf = {
      image = "ghcr.io/justarchinet/archisteamfarm:latest";
      autoStart = true;
      ports = [ "127.0.0.1:1242:1242" ]; # localhost only
      environment = {
        TZ = "Asia/Jakarta";
      };
      volumes = [
        "/mnt/homelab/appdata/asf:/app/config"
        "/mnt/homelab/appdata/asf/plugins:/app/plugins"
        "${freePackages}:/app/plugins/FreePackages:ro"
      ];
    };
  };
}
