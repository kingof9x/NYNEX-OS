# The Pixelbook Go's disk, as code (disko). Same layout idea as Omarchy:
# a 1 GB EFI partition, the rest LUKS-encrypted, btrfs inside with subvolumes.
#
# WARNING: running disko with this file ERASES the whole drive.
#
# Check the drive name on the laptop first with `lsblk` (NVMe models show
# nvme0n1, eMMC models show mmcblk0) and fix `device` below if needed.
{
  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/nvme0n1"; # TODO: confirm with lsblk
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        root = {
          size = "100%";
          content = {
            type = "luks";
            name = "root"; # unlocks as /dev/mapper/root, like Omarchy
            settings.allowDiscards = true;
            # disko asks for the passphrase interactively while formatting.
            content = {
              type = "btrfs";
              extraArgs = [ "-f" ];
              subvolumes = {
                "@" = { mountpoint = "/"; mountOptions = [ "compress=zstd" "noatime" ]; };
                "@home" = { mountpoint = "/home"; mountOptions = [ "compress=zstd" "noatime" ]; };
                "@nix" = { mountpoint = "/nix"; mountOptions = [ "compress=zstd" "noatime" ]; };
                "@log" = { mountpoint = "/var/log"; mountOptions = [ "compress=zstd" "noatime" ]; };
                # Swap file for hibernation (Omarchy sets hibernation up too).
                # 16G = the i7 model's RAM. Hibernation also needs resume_offset: see docs.
                "@swap" = { mountpoint = "/.swapvol"; swap.swapfile.size = "16G"; };
              };
            };
          };
        };
      };
    };
  };
}
