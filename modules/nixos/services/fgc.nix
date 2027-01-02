# my.fgc.enable: Free Games Claimer Remaster (Python edition, built-in scheduler).
{ config, lib, ... }:

let
  cfg = config.my.fgc;
in
{
  options.my.fgc.enable = lib.mkEnableOption "Free Games Claimer Remaster container";

  config = lib.mkIf cfg.enable {
    my.podman.enable = lib.mkDefault true;

    sops.secrets.fgc_env = {
      sopsFile = ../../../secrets/fgc.env;
      format = "dotenv";
    };

    virtualisation.oci-containers.containers.fgc = {
      image = "ghcr.io/p-adamiec/free-games-claimer-remaster:latest";
      autoStart = true; # Built-in scheduler runs every 12h by default
      ports = [ "127.0.0.1:7080:7080" ]; # noVNC -> http://127.0.0.1:7080
      volumes = [ "/mnt/homelab/appdata/fgc:/fgc/data" ];
      environmentFiles = [ config.sops.secrets.fgc_env.path ];
      environment = {
        STORES = "epic,fab,gog,ms,ubi,itchio";
        SCHEDULER_TIMEZONE = "Asia/Jakarta";
        BROWSER_TIMEZONE = "Asia/Jakarta";
        VNC_LOGIN_TIMEOUT = "300";
      };
    };
  };
}
