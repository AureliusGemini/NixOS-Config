# 500GB WD HDD (sda, Btrfs) used only for homelab services + Podman storage.
# One-time setup (immutable mountpoint, subvolumes): docs/HOMELAB.md
{ ... }:

{
  fileSystems."/mnt/homelab" = {
    device = "/dev/disk/by-uuid/e8158e89-e443-42e3-82de-0136ad1b68f4";
    fsType = "btrfs";
    options = [
      "defaults"
      "compress=zstd"
      "noatime"
      "nofail"
      "x-udisks-internal"
      "x-systemd.device-timeout=5s" # don't hang boot for 90s if the disk is missing
    ];
  };

  my.podman = {
    enable = true;
    graphRoot = "/mnt/homelab/containers/storage";
  };

  sops.age.keyFile = "/var/lib/sops-nix/key.txt";

  systemd.tmpfiles.rules = [
    "d /mnt/homelab/appdata 0755 root root -"
    "d /mnt/homelab/appdata/asf/plugins 0755 root root -"
  ];
}
