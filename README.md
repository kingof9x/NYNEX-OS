# NYNEX-OS
NYNEX OS is a customized version of omarchy with my custom tools, themes, branding, and custom modifications for may computers.

It is built with Nix: one flake describes each machine, so an install, a rebuild
or a future installer image all come out the same.

## Status

| Machine | State |
|---|---|
| Pixelbook Go (`pixelbook-go`) | First NixOS draft: boot fixes, audio, thermal, keyboard, plain Hyprland. Not installed yet. See [docs/pixelbook-go-install.md](docs/pixelbook-go-install.md) |
| GPD Pocket 4 | Stays on Arch Omarchy 4.6.1. Its state is recorded with [tools/nynex-baseline](tools/nynex-baseline/nynex-baseline) as the reference for NYNEX. See [docs/gpd-baseline.md](docs/gpd-baseline.md) |

## Layout

| Path | What it is |
|---|---|
| `flake.nix` | Inputs (nixpkgs 26.11, Home Manager, disko, Omarchy v4.6.1) and one system per machine |
| `hosts/<machine>/` | That machine: disk layout, bootloader, user, hardware file |
| `modules/hardware/` | Hardware fixes, one file per laptop model |
| `modules/nynex/` | What every NYNEX machine gets. `omarchy.nix` is where the Omarchy layer will go |
| `tools/` | Scripts that run on the machines |
| `docs/` | Install steps and test plans |

The hardware fixes come from
[kingof9x/Omarchy-plugins-and-mods.](https://github.com/kingof9x/Omarchy-plugins-and-mods.) (`hardware/`), where
they were worked out on Arch.
