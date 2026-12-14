# Normally written by `nixos-generate-config`. This is a hand-written first draft
# for the Pixelbook Go. After booting the NixOS installer on the laptop, compare
# it with what the machine reports and paste in anything missing:
#   nixos-generate-config --no-filesystems --show-hardware-config
# (--no-filesystems because disk.nix describes the disks.)
# Do NOT add "i915" to either list below: see modules/hardware/pixelbook-go.nix.
{ config, lib, modulesPath, ... }:

{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  boot.initrd.availableKernelModules = [
    "xhci_pci"    # USB-C ports (USB keyboard / stick at the LUKS prompt)
    "nvme"        # internal SSD on NVMe models
    "sdhci_pci"   # internal eMMC on eMMC models
    "mmc_block"
    "usb_storage"
    "sd_mod"
  ];
  boot.kernelModules = [ "kvm-intel" ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
