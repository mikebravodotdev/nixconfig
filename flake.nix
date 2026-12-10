{
  description = "my primary flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    # Deliberately not following our nixpkgs pin here: home-manager/master's
    # module system has needed nixpkgs internals (e.g. lib/services) that
    # our nixpkgs-unstable pin doesn't have yet. Let it use its own tested pin.
    home-manager.url = "github:nix-community/home-manager/master";
    nixvim.url = "github:nix-community/nixvim";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";
    cliamp.url = "github:bjarneo/cliamp";
    # Declarative Flatpak installs, for Linux GUI apps with no nixpkgs
    # package and no squashfs AppImage (e.g. ProtonPlus, which only ships a
    # DwarFS-packed AppImage that nixpkgs' appimageTools can't extract).
    nix-flatpak.url = "github:gmodena/nix-flatpak";
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs, home-manager, nixvim, cliamp, nix-flatpak }:
  let
    username = "mikebravo";

    # Passed to every home-manager module, on both platforms.
    homeSpecialArgs = { inherit nixvim cliamp username; };

    # macOS: nix-darwin owns the system layer (defaults, Homebrew, Touch ID)
    # and runs home-manager as a module for everything user-level.
    # Same config for every Mac apart from the hostname, which is passed in
    # per entry below and used by darwin/configuration.nix. Add per-host
    # modules to a given entry if/when a machine needs to diverge (e.g. a
    # trimmed Homebrew cask list).
    # `profile` is "full" (big-disk/RAM desktop) or "lean" (portable laptop);
    # it gates heavy casks, packages and LSPs.
    mkDarwinSystem = { hostname, profile ? "full", system ? "aarch64-darwin" }: nix-darwin.lib.darwinSystem {
      specialArgs = { inherit (inputs) self; inherit username hostname profile; };

      modules = [
        { nixpkgs.hostPlatform = system; }
        ./darwin/configuration.nix
        # ./darwin/NSGlobalDomain.nix # Global configurations
        # ./darwin/trackpad.nix # My custom trackpad settings
        ./darwin/homebrew.nix

        home-manager.darwinModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          # Move aside any pre-existing ~/.bashrc etc. instead of refusing to activate.
          home-manager.backupFileExtension = "hm-backup";
          home-manager.extraSpecialArgs = homeSpecialArgs // { inherit profile; };
          # home/linux.nix sets services.flatpak, so the option must exist here too.
          home-manager.sharedModules = [ nix-flatpak.homeManagerModules.nix-flatpak ];
          home-manager.users.${username} = import ./home;
        }
      ];
    };

    # NixOS: hardware lives in hosts/<hostname>/ (hardware-configuration.nix +
    # default.nix); home-manager runs as a module and reuses ./home unchanged.
    mkNixos = { hostname, system ? "x86_64-linux" }: nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit username; };
      modules = [
        { nixpkgs.config.allowUnfree = true; }
        ./hosts/${hostname}
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "hm-backup";
          home-manager.extraSpecialArgs = homeSpecialArgs // { profile = "full"; };
          home-manager.sharedModules = [ nix-flatpak.homeManagerModules.nix-flatpak ];
          home-manager.users.${username} = import ./home;
        }
      ];
    };
  in
  {
    darwinConfigurations = {
      "Hermes" = mkDarwinSystem { hostname = "Hermes"; profile = "full"; };
      "Athena" = mkDarwinSystem { hostname = "Athena"; profile = "lean"; };
    };

    nixosConfigurations = {
      bigGuy = mkNixos { hostname = "bigGuy"; };
      myVictus = mkNixos { hostname = "myVictus"; };
    };
  };
}
