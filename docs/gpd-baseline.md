# GPD Pocket 4: Omarchy baseline for NYNEX

The GPD Pocket 4 stays on Arch Omarchy (4.6.1) while NYNEX is built on Nix. Its
current state is the reference: when NYNEX runs on a machine, it should pass the
same checks and have the same tools, plugins and settings.

This has two parts: an automatic report (`tools/nynex-baseline`) and a short list
of things only a person can check.

## 1. Automatic report

On the GPD, in a terminal inside the Hyprland session (no sudo needed, changes nothing):

```bash
git clone https://github.com/kingof9x/NYNEX-OS ~/Work/NYNEX-OS   # or git pull
~/Work/NYNEX-OS/tools/nynex-baseline/nynex-baseline
```

It writes `~/nynex-baseline/<date>-<host>/`:

| File | What it holds |
|---|---|
| `summary.md` | Omarchy version, kernel, kernel options, and a PASS/FAIL table |
| `packages-explicit.txt`, `packages-foreign.txt` | Everything installed on purpose; AUR / hand-installed |
| `services-*.txt` | Enabled and failed system and user services |
| `hyprland-*.txt` | Hyprland version, monitors (rotation), config errors, input devices |
| `omarchy-plugins.txt`, `omarchy-theme.txt` | Bar plugins and active theme |
| `config-files.sha256` | Names and checksums of `~/.config/hypr`, `~/.config/omarchy`, `~/.local/bin`, `~/.agents/bin`, ... (no file contents, so no tokens leak) |
| `cmdline.d.txt`, `mkinitcpio.d.txt`, `boot-entries.txt` | Boot setup |
| `kernel-errors.txt` | Kernel errors this boot |

What it checks: Omarchy version, Hyprland config errors, boot screen rotation,
failed services, the services NYNEX depends on (greetd, power profiles, Bluetooth,
iwd, fingerprint, GPD fan / touchpad / pinch-zoom, winplug, NYNEX shutdown logo),
audio outputs, network, Bluetooth, battery, touchscreen, touchpad, fingerprint
reader, fan, hibernation, and whether the NYNEX tools (`tasks`, `undo-task`,
`redo-task`, `snapshot-note`, `hdmi-capture`, `flea`) are on the PATH.

Run it again after any big change and compare two reports:

```bash
nynex-baseline --diff ~/nynex-baseline/<old> ~/nynex-baseline/<new>
```

Commit the summary (not the whole folder) to `baselines/gpd-pocket-4/` in this
repo once you've read it; the package and service lists are safe to commit too.

## 2. Manual checks

Tick these on the GPD now; they become the test list for NYNEX on each machine.

| Feature | How to check | GPD on Omarchy |
|---|---|---|
| Boot splash and LUKS prompt upright | reboot | ⬜ |
| NYNEX boot logo and shutdown logo | reboot | ⬜ |
| Desktop rotated correctly | look | ⬜ |
| Touchscreen follows rotation | tap corners | ⬜ |
| Pinch zoom in terminals | pinch in Ghostty | ⬜ |
| Touchpad scroll direction | two-finger scroll | ⬜ |
| Fingerprint login and after hibernate | lock, unlock with finger | ⬜ |
| Fan speeds up under load | `stress` or a build | ⬜ |
| Speakers, headphones, mic | play / record | ⬜ |
| Webcam | `omarchy` camera or browser | ⬜ |
| Wi-Fi, Bluetooth | use | ⬜ |
| Suspend and resume | close lid | ⬜ |
| Hibernate | `systemctl hibernate` | ⬜ |
| External display / HDMI capture card app | plug in | ⬜ |
| Bar, dock and all plugins load | look at the bar | ⬜ |
| Theme (hack-the-planet), fonts, fastfetch logo | `fastfetch` | ⬜ |
| Task/undo tool | `tasks`, `undo-task` | ⬜ |
| Claude Code and its config | `claude` | ⬜ |
