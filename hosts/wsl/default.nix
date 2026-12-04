# WSL2 laptop host (ThinkPad X380).
# This file only holds WSL settings and feature toggles. Shared modules live in
# modules/nixos/ (the containers are in modules/nixos/services/).
{ pkgs, user, ... }:

{
  system.stateVersion = "26.05";

  networking.hostName = "nixos-wsl";

  wsl = {
    enable = true;
    defaultUser = user.name;
  };

  # Raise inotify limit so VS Code doesn't lag/spin scanning big projects
  boot.kernel.sysctl."fs.inotify.max_user_watches" = 524288;

  # ---- Services that travel with the laptop ----
  my.podman.enable = true;
  my.asf.enable = true;
  my.n8n.enable = true;
  my.fgc.enable = true;

  # Global toolchains. (Idea for later: move these into per-project devShells.)
  environment.systemPackages = with pkgs; [
    gcc
    python3
    nodejs
    go
    ripgrep

    repomix

    ghdl        # VHDL compiler & simulator (supports VHDL-93/2008)
    vhdl-ls     # rust_hdl language server (autocomplete, go-to-def, diagnostics)
    gtkwave     # GUI waveform viewer (runs via WSLg) to inspect .ghw / .vcd testbench dumps
    yosys       # Open-source RTL synthesis (checks if your VHDL is synthesizable & generates netlists)
    ghdl-yosys-plugin # Bridges GHDL into Yosys so Yosys can read VHDL directly
    nvc         # Fast modern VHDL-2008/2019 simulator (great alternative if GHDL hits edge cases)
    gnumake     # Automate `ghdl -a`, `ghdl -e`, `ghdl -r`, and `gtkwave` runs with a Makefile
  ];
}
