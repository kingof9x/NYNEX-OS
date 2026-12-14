# NYNEX: what every NYNEX machine gets, whatever its hardware.
#
# For now this is a plain Hyprland desktop, enough to boot, log in and test the
# hardware fixes. The Omarchy layer (Omarchy v4.6.1's configs, scripts, menus,
# themes and shell, adapted for NixOS) goes in ./omarchy.nix next, and the
# NYNEX branding, tools and plugins after that.
{ config, lib, pkgs, ... }:

{
  imports = [ ./omarchy.nix ];

  # --------------------------------------------------------------- Desktop
  programs.hyprland = {
    enable = true;
    withUWSM = true; # Omarchy starts Hyprland through uwsm too
  };

  # Login screen. Omarchy uses greetd as well; this is a plain text greeter
  # until the NYNEX login theme is ported.
  services.greetd = {
    enable = true;
    settings.default_session.command =
      "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd 'uwsm start hyprland-uwsm.desktop'";
  };

  # --------------------------------------------------------------- Network
  # Omarchy uses iwd (its Wi-Fi menu is `impala`).
  networking.wireless.iwd = {
    enable = true;
    settings.General.EnableNetworkConfiguration = true;
  };
  networking.networkmanager.enable = false;

  # ------------------------------------------------------------------ Apps
  # A minimum to get around before the Omarchy layer exists.
  environment.systemPackages = with pkgs; [
    alacritty ghostty kitty
    impala bluetui
    chromium
    git curl wget helix nano
    fastfetch btop
    wl-clipboard grim slurp
    pciutils usbutils alsa-utils
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono # Omarchy's default font
    noto-fonts
    noto-fonts-color-emoji
  ];

  programs.git.enable = true;
  security.polkit.enable = true;
  services.gvfs.enable = true;
}
