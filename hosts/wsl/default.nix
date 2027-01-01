# WSL2 laptop host (ThinkPad X380).
# This file only holds WSL settings and feature toggles. Shared modules live in
# modules/nixos/ (the containers are in modules/nixos/services/).
{
  config,
  lib,
  pkgs,
  user,
  ...
}:

{
  system.stateVersion = "26.05";

  networking.hostName = "nixos-wsl";

  wsl = {
    enable = true;
    defaultUser = user.name;
  };

  # Ensure user@1000.service starts immediately at boot instead of timing out
  # WSL's CreateLoginSession during heavy boot I/O.
  users.users.${user.name}.linger = true;

  # Raise inotify limit so VS Code doesn't lag/spin scanning big projects
  boot.kernel.sysctl."fs.inotify.max_user_watches" = 524288;

  # ---- Services that travel with the laptop ----
  my.podman.enable = true;
  my.asf.enable = false;
  my.n8n.enable = false;
  my.fgc.enable = false;

  # Only apply ordering overrides when the respective container service is enabled,
  # otherwise systemd sees an incomplete stub unit file ("bad unit file setting").
  systemd.services = {
    podman-asf = lib.mkIf config.my.asf.enable {
      after = [ "user@1000.service" ];
      wants = [ "user@1000.service" ];
    };
    podman-n8n = lib.mkIf config.my.n8n.enable {
      after = [ "user@1000.service" ];
      wants = [ "user@1000.service" ];
    };
    podman-fgc = lib.mkIf config.my.fgc.enable {
      after = [ "user@1000.service" ];
      wants = [ "user@1000.service" ];
    };
  };

  # Global toolchains. (Idea for later: move these into per-project devShells.)
  environment.systemPackages = with pkgs; [
    gcc
    nodejs
    go
    rustc
    ripgrep

    python3
    micromamba # lightweight conda replacement
    uv # Fast Python package & virtual environment manager

    ghdl # VHDL compiler & simulator (supports VHDL-93/2008)
    vhdl-ls # rust_hdl language server (autocomplete, go-to-def, diagnostics)
    gtkwave # GUI waveform viewer (runs via WSLg) to inspect .ghw / .vcd testbench dumps
    (yosys.withPlugins [ yosys-ghdl ])
    nvc # Fast modern VHDL-2008/2019 simulator (great alternative if GHDL hits edge cases)
    gnumake # Automate `ghdl -a`, `ghdl -e`, `ghdl -r`, and `gtkwave` runs with a Makefile
  ];
}
