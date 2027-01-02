# Root SSD (Btrfs) options, bcache pool at /mnt/storage, swap, trim/scrub.
{ lib, ... }:

{
  fileSystems =
    lib.genAttrs [ "/" "/nix" "/home" ] (_: {
      options = [
        "compress=zstd"
        "noatime"
      ];
    })
    // {
      "/mnt/storage" = {
        device = "/dev/disk/by-uuid/5a1c9e0a-cafd-4f46-a596-f33e7abd9387";
        fsType = "btrfs";
        options = [
          "defaults"
          "nofail"
          "x-udisks-internal"
          "compress=zstd"
        ];
      };
    };

  # Hide the eject button for bcache0 in Dolphin / udisks2.
  services.udev.extraRules = ''
    ENV{ID_FS_UUID}=="5a1c9e0a-cafd-4f46-a596-f33e7abd9387", ENV{UDISKS_SYSTEM}="1", ENV{UDISKS_IGNORE}="1"
  '';

  services.fstrim.enable = true;
  services.btrfs.autoScrub.enable = true;

  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8192;
    }
  ];
}
