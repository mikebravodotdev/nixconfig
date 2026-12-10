# hosts/desktop-common.nix
# The KDE Plasma desktop's system layer, shared by every NixOS host: session,
# audio, system-level apps. Per-machine things (hostname, disks, GPU quirks)
# live in hosts/<name>/. Hardware shared by all AMD machines is in
# hosts/amd-common.nix, imported from each host's hardware-configuration.nix.
# See docs/linux-desktop.md.

{ pkgs, username, ... }:

{
  time.timeZone = "America/New_York"; # adjust if wrong
  i18n.defaultLocale = "en_US.UTF-8";

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # keybase-gui bundles Electron 28 (EOL, multiple known CVEs) and is
  # blocked by nixpkgs' insecure-package check by default; allowed anyway
  # since we actually want the GUI (see services.keybase.enable below).
  # Re-pin the version string if a nixpkgs update bumps keybase-gui and this
  # starts failing again.
  nixpkgs.config.permittedInsecurePackages = [ "keybase-gui-6.5.1" ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  users.users.${username} = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" "input" "podman" ];
  };
  networking.networkmanager.enable = true;

  # Desktop: KDE Plasma 6 on Wayland, logging in through SDDM. KWin hands
  # XWayland games the monitor's real modes/refresh rates (GNOME's Mutter
  # doesn't), and supports VRR. The Plasma module brings portals, polkit
  # agent, udisks2, upower and the rest of the session plumbing.
  services.displayManager.sddm = { enable = true; wayland.enable = true; };
  services.desktopManager.plasma6.enable = true;
  services.displayManager.defaultSession = "plasma"; # the Wayland session
  security.polkit.enable = true; # 1Password's polkit policy below needs it
  services.pipewire = { enable = true; alsa.enable = true; pulse.enable = true; };

  # Base tools, system-wide so they exist for root, recovery shells and the
  # very first `nixos-rebuild` (flakes need git). Day-to-day neovim is the
  # nixvim setup in home/neovim.nix; this is the plain one for root/sudo.
  environment.systemPackages = with pkgs; [
    mangohud # launch option: mangohud %command%
    git
    curl
    wget
    neovim

    # services.keybase.enable (below) only installs the CLI/daemon; on first
    # run it writes ~/.config/autostart/keybase_autostart.desktop with
    # `Exec=... run_keybase`, which comes from the GUI package and crashes
    # (exit 127) without it.
    keybase-gui
  ];

  services.printing.enable = true; # CUPS

  hardware.bluetooth.enable = true;
  services.upower.enable = true; # hosts/myVictus tunes its battery thresholds

  # System-level installs: browser integration, polkit and FUSE need this
  # layer, not home-manager.
  services.flatpak.enable = true;
  programs.steam = {
    enable = true;
    # Declarative Proton-GE (appears in Steam's compatibility dropdown).
    # nixpkgs has no Proton-CachyOS package; ProtonPlus covers that one.
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };
  programs.gamemode.enable = true; # launch option: gamemoderun %command%
  programs.gamescope.enable = true;
  hardware.steam-hardware.enable = true;
  programs._1password.enable = true;
  programs._1password-gui = { enable = true; polkitPolicyOwners = [ username ]; };
  virtualisation.podman.enable = true;
  services.keybase.enable = true;

  # Local LLM server (macOS: the ollama-app cask). Every host here is AMD,
  # so use the ROCm build; API listens on localhost:11434.
  services.ollama = {
    enable = true;
    package = pkgs.ollama-rocm;
  };
}
