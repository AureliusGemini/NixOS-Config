# my.ncro.enable: Nix Cache Route Optimizer (streams NARs, caches fastest route in SQLite).
{
  config,
  lib,
  inputs,
  ...
}:

let
  cfg = config.my.ncro;
in
{
  imports = [
    inputs.ncro.nixosModules.default
  ];

  options.my.ncro = {
    enable = lib.mkEnableOption "ncro Nix Cache Route Optimizer";

    port = lib.mkOption {
      type = lib.types.port;
      default = 8080;
      description = "Local port for ncro to listen on.";
    };

    upstreams = lib.mkOption {
      type = lib.types.listOf lib.types.attrs;
      default = [
        {
          url = "https://cache.nixos.org";
          priority = 10;
          public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
        }
        {
          url = "https://nix-community.cachix.org";
          priority = 20;
          public_key = "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
        }
      ];
      description = "Upstream binary caches configured for ncro.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.ncro = {
      enable = true;
      settings = {
        server.listen = "127.0.0.1:${toString cfg.port}";
        upstreams = cfg.upstreams;
        fallback_cache = {
          enabled = true;
          url = "https://cache.nixos.org";
          public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
        };
        logging.timestamps = false; # journald already records timestamps
      };
    };

    # ncro must be the only substituter for full routing benefit;
    # the module automatically appends upstream + fallback public_keys to trusted-public-keys.
    nix.settings.substituters = lib.mkForce [ "http://127.0.0.1:${toString cfg.port}" ];
  };
}
