# The Pixelbook Go as a whole: its hardware fixes, its disk, and the NYNEX desktop.
# Build and switch (on the laptop, from a clone of this repo):
#   sudo nixos-rebuild switch --flake .#pixelbook-go
{ config, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./disk.nix
    ../../modules/hardware/pixelbook-go.nix
    ../../modules/nynex
  ];

  networking.hostName = "NYNEX";

  # ------------------------------------------------------------- Bootloader
  # Limine, like Omarchy. Each `nixos-rebuild` adds a boot entry; the last 10 are
  # kept. The editor stays on so you can press E and add `nomodeset` to rescue a
  # glitched boot (same trick as on Arch).
  # MrChromebox's UEFI firmware is untouched by any of this.
  boot.loader.limine = {
    enable = true;
    efiSupport = true;
    enableEditor = true;
    maxGenerations = 10;
  };
  boot.loader.efi.canTouchEfiVariables = true;

  # Graphical LUKS password prompt. (NixOS 26.11 always uses systemd in the
  # initrd, which Plymouth needs; there is nothing to switch on for that.)
  boot.plymouth.enable = true; # NYNEX boot logo comes with tools/nynex-boot-logo later

  # ---------------------------------------------------------------- Locale
  # Copy from the Arch install: `timedatectl` and `localectl` on the laptop.
  time.timeZone = "America/New_York"; # TODO: confirm
  i18n.defaultLocale = "en_US.UTF-8";

  # ------------------------------------------------------------------ User
  # No password is stored here (this repo is public). Set it after install with:
  #   sudo nixos-enter --root /mnt -c 'passwd kingof9x'
  users.users.kingof9x = {
    isNormalUser = true;
    description = "Callum";
    extraGroups = [ "wheel" "video" "audio" "input" ];
  };

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" "@wheel" ];
  };
  # Weekly cleanup of old builds; boot entries above are not affected until gc.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # The NixOS release this machine was first installed with. Never change it
  # after install, even when upgrading: it guards data formats, not versions.
  system.stateVersion = "26.11";
}
