{
  # NYNEX OS: Omarchy with Callum's themes, tools and hardware fixes, built with Nix.
  #
  # New to Nix? A "flake" is the entry point. It names its inputs (other repos, each
  # pinned to an exact commit in flake.lock) and its outputs (here: one full system
  # per machine). `nixos-rebuild switch --flake .#pixelbook-go` builds the
  # `pixelbook-go` output and makes it the running system. Every build gets its own
  # boot menu entry, so a bad change is undone by booting the previous one.
  description = "NYNEX OS";

  inputs = {
    # The package collection and the NixOS modules. Pinned to the stable release
    # (26.11, Nov 2026). `nix flake update` moves the pin; nothing moves on its own.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # Manages files in your home folder (the job the `restore` script does on Arch).
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Describes the disk layout (partitions, LUKS, btrfs) as code, so an install
    # is one command and the future NYNEX installer can reuse it.
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Upstream Omarchy, pinned to the release the GPD runs. `flake = false` means
    # "just download the files"; the NYNEX Omarchy layer (not written yet, see
    # modules/nynex/omarchy.nix) will copy and patch them at build time.
    omarchy = {
      url = "github:basecamp/omarchy/v4.6.1";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, home-manager, disko, omarchy, ... }@inputs: {
    nixosConfigurations = {
      # Google Pixelbook Go (Atlas), hostname NYNEX. First NixOS target.
      pixelbook-go = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          disko.nixosModules.disko
          home-manager.nixosModules.home-manager
          ./hosts/pixelbook-go
        ];
      };

      # GPD Pocket 4: stays on Arch Omarchy for now. Its current state is captured
      # with tools/nynex-baseline so NYNEX can be checked against it later.
    };
  };
}
