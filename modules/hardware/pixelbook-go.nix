# Google Pixelbook Go (board "Atlas", Intel Amber Lake i7-8500Y, i915 graphics).
#
# Every fix here comes from what Omarchy (Arch) needed to boot and work on this
# laptop. The source for each one is
# kingof9x/Omarchy-plugins-and-mods. → hardware/pixelbook-go/ (README.md, REBUILD.md).
# On Arch these were hand edits in /etc; here they are settings, so a reinstall
# or a new NYNEX image gets them automatically.
{ config, lib, pkgs, ... }:

{
  # ---------------------------------------------------------------- Kernel
  # Arch: `linux-omarchy` 7.2.15+ glitched the screen even with the i915 options
  # below; `linux-lts` (6.18) works. NixOS's default kernel IS the newest LTS, so
  # this line only makes that choice explicit. Check after install: `uname -r`
  # should print 6.18.x (or the newer LTS that nixpkgs ships).
  # To try a newer kernel later: pkgs.linuxPackages_latest, then reboot; if the
  # screen glitches, pick the previous entry in the boot menu.
  boot.kernelPackages = pkgs.linuxPackages;

  # Arch: added to /etc/default/limine. Turns off Panel Self Refresh and display
  # power-saving states, which cause the flickering lines on this panel.
  # Do NOT add i915.enable_fbc=0: it makes the glitch worse (FIFO underruns).
  boot.kernelParams = [
    "i915.enable_psr=0"
    "i915.enable_dc=0"
  ];

  # ---------------------------------------------------- Boot splash (no early KMS)
  # Arch: /etc/mkinitcpio.conf.d/zz-no-kms.conf removed the `kms` hook, because
  # i915 loading in the initramfs glitched the splash and the LUKS password screen.
  # NixOS does not put i915 in the initramfs unless something asks for it, so the
  # splash runs on the plain firmware framebuffer and i915 loads after unlock.
  # This check stops the build if any module (for example nixos-hardware's
  # common/gpu/intel) ever adds it back.
  assertions = [
    {
      assertion = !(lib.elem "i915" (config.boot.initrd.kernelModules ++ config.boot.initrd.availableKernelModules));
      message = "Pixelbook Go: i915 must not load in the initrd (glitched splash / LUKS prompt). See modules/hardware/pixelbook-go.nix.";
    }
  ];

  # ------------------------------------------------------------- Firmware, CPU
  hardware.enableRedistributableFirmware = true; # Wi-Fi, audio DSP topology files
  hardware.cpu.intel.updateMicrocode = true;
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver # VA-API video decode (Chromium hardware decoding)
      intel-vaapi-driver
    ];
  };

  # ------------------------------------------------------------------- Audio
  # The kernel uses the Intel "avs" audio driver on this machine (cards
  # avs_max98373 = speakers, avs_dmic = mic, avs_da7219 = headphone jack).
  # Pinning it here so a kernel default change can't switch it to SOF.
  boot.extraModprobeConfig = ''
    options snd-intel-dspcfg dsp_driver=4
  '';

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    # Arch: ~/.config/wireplumber/wireplumber.conf.d/pixelbook-speakers-pro-audio.conf.
    # The HiFi profiles are broken on this kernel, so force Pro Audio and name the
    # outputs. Same file, unchanged; installed system-wide here.
    wireplumber.configPackages = [
      (pkgs.writeTextDir "share/wireplumber/wireplumber.conf.d/51-pixelbook-go-pro-audio.conf"
        (builtins.readFile ./pixelbook-go/pixelbook-speakers-pro-audio.conf))
    ];
  };
  # Not ported: pixelbook-speaker-gain.service. It fails on Arch too (broken
  # here-document) and the speakers work without it. Port it once it's fixed.
  # Known bug, no fix: the headphone jack is dead after suspend (DA7219 codec,
  # docs/da7219-headphone-resume-bug.md in the other repo).

  # ----------------------------------------------------------------- Thermal
  # Arch: thermald's --adaptive mode misreads the firmware trip points and pins
  # the CPU at 400-700 MHz. Use the hand-written config instead. The NixOS
  # module passes --config-file and does not use --adaptive.
  # Do NOT bring back pixelbook-power-profile-sync (removed 2026-12-11).
  services.thermald = {
    enable = true;
    configFile = ./pixelbook-go/thermal-conf.xml;
  };

  # ---------------------------------------------------------------- Keyboard
  # The keyboard has no Delete key: Shift+Backspace = Delete, everywhere.
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings.shift.backspace = "delete";
    };
  };

  # Keyboard backlight (/sys/class/leds/chromeos::kbd_backlight) follows screen
  # brightness. The scripts (brightness-with-keyboard, kbd-backlight-resume-watch)
  # call Omarchy commands, so they arrive with the Omarchy layer. brightnessctl
  # needs to be allowed to write the LED without root:
  environment.systemPackages = [ pkgs.brightnessctl ];
  users.groups.video = { };
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="leds", KERNEL=="chromeos::kbd_backlight", RUN+="${pkgs.coreutils}/bin/chgrp video /sys/class/leds/%k/brightness", RUN+="${pkgs.coreutils}/bin/chmod g+w /sys/class/leds/%k/brightness"
  '';

  # ------------------------------------------------------ Touch, power, misc
  services.libinput.enable = true;   # touchpad + touchscreen
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;
  hardware.bluetooth.enable = true;  # untested on Arch too
  services.fwupd.enable = true;

  # Webcam (IMX208 on IPU3): not working on Arch either. Needs an unreleased
  # libcamera sensor helper. Left out until that lands.
}
