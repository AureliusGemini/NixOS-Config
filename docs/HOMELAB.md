# Homelab drive (`/mnt/homelab`) + Podman storage

Desktop only. Drive: 500GB WD HDD (`sda`), Btrfs, UUID `e8158e89-e443-42e3-82de-0136ad1b68f4`.
Declared in `hosts/desktop/homelab.nix`; Podman is configured in
`modules/nixos/features/podman.nix`.

## Fresh-install setup (before the first `switch`)

```bash
# 1. Mountpoint that cannot be written to while the disk is NOT mounted.
#    (nofail lets boot continue without the disk; without this, Podman could
#    silently fill the root SSD underneath a missing mount.)
sudo mkdir -p /mnt/homelab
sudo chattr +i /mnt/homelab

# 2. Rebuild
nh os test    # try first
nh os switch

# 3. After it is mounted: separate subvolumes
findmnt /mnt/homelab                                 # confirm it is mounted
sudo btrfs subvolume create /mnt/homelab/containers  # images/layers: re-pullable
sudo btrfs subvolume create /mnt/homelab/appdata     # service data: BACK THIS UP
