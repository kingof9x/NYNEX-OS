# Installing NYNEX (NixOS) on the Pixelbook Go: first draft

Status: **draft, not tried on the laptop yet.** The configuration builds (it was
evaluated against NixOS 26.11 and its boot image was built and checked: Plymouth
is in it, the `i915` driver is not). Nothing has been tested on real hardware.

This replaces Omarchy (Arch) on the Pixelbook. **The install erases the drive.**
To go back, follow `hardware/pixelbook-go/REBUILD.md` in
`kingof9x/Omarchy-plugins-and-mods.`.

## What carries over from the Omarchy install, and where it lives now

| Arch / Omarchy fix | NixOS setting | File |
|---|---|---|
| `linux-lts` instead of `linux-omarchy` | `boot.kernelPackages = pkgs.linuxPackages` (NixOS's default is the newest LTS: 6.18.67 today, the same series that works on Arch) | `modules/hardware/pixelbook-go.nix` |
| `i915.enable_psr=0 i915.enable_dc=0` in `/etc/default/limine` | `boot.kernelParams` | same |
| `zz-no-kms.conf` (no `kms` hook) | NixOS leaves i915 out of the initrd by default; an assertion stops the build if anything adds it | same |
| WirePlumber Pro Audio file | `services.pipewire.wireplumber.configPackages` (same file) | same + `pixelbook-go/` |
| thermald config + override (no `--adaptive`) | `services.thermald.configFile` | same + `pixelbook-go/` |
| keyd Shift+Backspace = Delete | `services.keyd` | same |
| Limine with an editable menu | `boot.loader.limine` with `enableEditor = true` | `hosts/pixelbook-go/default.nix` |
| LUKS + btrfs (Omarchy's installer) | disko layout | `hosts/pixelbook-go/disk.nix` |

Waiting for the Omarchy layer: keyboard backlight scripts, Hyprland bindings and
autostart, bar/plugins, theme, branding. Not ported on purpose: the speaker gain
service (broken on Arch too) and `pixelbook-power-profile-sync` (removed).

## Before you start

1. Read `hosts/pixelbook-go/disk.nix` and `hosts/pixelbook-go/default.nix`.
   Three values need checking: the drive name (`device`), the swap size, and the
   time zone.
2. Download the **NixOS 26.11 minimal ISO** (x86_64) from nixos.org and put it on
   the Ventoy stick next to the Omarchy ISO (or write it to its own stick).

## 1. Boot the installer

The NixOS ISO's boot menu is visible, so no Ventoy config swap is needed.
Pick the **nomodeset** entry (in the "HiDPI, Quirks and Accessibility" submenu),
or highlight the normal entry, press **E** and add ` nomodeset` to the `linux`
line. Same reason as with Omarchy: without it the screen glitches. The minimal
ISO is a text console, so `nomodeset` costs nothing.

## 2. Network and the repo

```bash
sudo nmtui                      # join Wi-Fi
nix-shell -p git
git clone https://github.com/kingof9x/NYNEX-OS
cd NYNEX-OS
lsblk                           # nvme0n1 or mmcblk0? fix disk.nix if needed
```

## 3. Partition, encrypt and mount (ERASES THE DRIVE)

```bash
sudo nix --experimental-features "nix-command flakes" \
  run github:nix-community/disko/latest -- \
  --mode destroy,format,mount ./hosts/pixelbook-go/disk.nix
```

It asks for the LUKS passphrase. Afterwards everything is mounted under `/mnt`.

## 4. Compare the hardware file

```bash
nixos-generate-config --no-filesystems --show-hardware-config
```

Copy any module in its `boot.initrd.availableKernelModules` list that is missing
from `hosts/pixelbook-go/hardware-configuration.nix`, **except `i915`**.

## 5. Install

```bash
sudo nixos-install --flake .#pixelbook-go --no-root-passwd
sudo nixos-enter --root /mnt -c 'passwd kingof9x'
sudo cp -r ~/NYNEX-OS /mnt/home/kingof9x/ && sudo nixos-enter --root /mnt -c 'chown -R kingof9x:users /home/kingof9x/NYNEX-OS'
reboot
```

The first install creates `flake.lock` (the exact versions used). Commit it.

## 6. Checks after the first boot

Same checks as the Omarchy runbook:

| Check | Command | Expected |
|---|---|---|
| Kernel | `uname -r` | 6.18.x |
| Kernel options | `cat /proc/cmdline` | has `i915.enable_psr=0 i915.enable_dc=0` |
| No display errors | `journalctl -b -k \| grep -iE 'underrun\|i915.*error'` | nothing |
| Splash and LUKS prompt | look | no flickering lines |
| Desktop | log in at the greeter | Hyprland starts, no glitches |
| Audio | `pactl list cards \| grep -E 'Name\|Active Profile'` | max98373, dmic, da7219 on `pro-audio` |
| Thermal | `journalctl -u thermald -b \| grep -i 'config file'` | names the NYNEX config |
| CPU not stuck slow | `cat /sys/class/powercap/intel-rapl:0/constraint_0_power_limit_uw` | 9000000 or more |
| Shift+Backspace | in a terminal | deletes forward |
| Keyboard backlight | `brightnessctl -d 'chromeos::kbd_backlight' set 50%` (no sudo) | lights up |
| Wi-Fi, touchpad, touchscreen, suspend | use them | work |

If the screen glitches: at the Limine menu press **E**, add ` nomodeset`,
boot, and pick an older entry next time.

## 7. Day to day

```bash
cd ~/NYNEX-OS
sudo nixos-rebuild switch --flake .#pixelbook-go   # apply a change
nix flake update && sudo nixos-rebuild switch --flake .#pixelbook-go   # update everything
```

## Later: hibernation

Omarchy sets hibernation up for you; here it needs two lines once the swap file
exists. Run `sudo btrfs inspect-internal map-swapfile -r /.swapvol/swapfile`, then
add to `hosts/pixelbook-go/default.nix`:

```nix
boot.resumeDevice = "/dev/mapper/root";
boot.kernelParams = [ "resume_offset=<the number it printed>" ];
```
