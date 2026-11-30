# WSL laptop user environment: shared modules only (add WSL-only toggles here).
{ ... }:

{
  imports = [ ./default.nix ];

  my.nixpkgsDev.enable = true;
}
