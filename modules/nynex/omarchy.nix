# The Omarchy layer: placeholder.
#
# Plan (agreed 2026-12-13): NYNEX owns its own copy of this layer, starting from
# the MIT-licensed adaptation code in zicochaos/omarchy-nix (keep its copyright
# notice), pointed at the `omarchy` flake input (basecamp/omarchy v4.6.1) instead
# of that project's snapshot. It will:
#   1. copy the Omarchy tree into the Nix store and apply NixOS patches
#      (pacman calls, /usr paths, read-only files), failing loudly when a patch
#      no longer fits a new Omarchy release;
#   2. package the apps nixpkgs lacks, and pin Hyprland / Quickshell to the
#      versions Omarchy expects;
#   3. use Home Manager to put Omarchy's ~/.config files in place.
#
# Until then `nynex.omarchy.enable` is false and the machine runs the plain
# Hyprland desktop from ./default.nix.
{ config, lib, inputs, ... }:

{
  options.nynex.omarchy.enable = lib.mkEnableOption "the Omarchy layer (not written yet)";

  config = lib.mkIf config.nynex.omarchy.enable {
    assertions = [{
      assertion = false;
      message = "nynex.omarchy.enable: the Omarchy layer is not written yet (source pinned at ${inputs.omarchy}).";
    }];
  };
}
