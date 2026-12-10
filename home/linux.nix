# home/linux.nix
# Linux-only (NixOS) bits: fonts and GUI apps, the Linux counterpart to
# ../darwin/homebrew.nix. The desktop itself (KDE Plasma) is system-level, in
# ../hosts/desktop-common.nix.

{ config, pkgs, lib, ... }:

{
  imports = [ ./appimages ];

  config = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    # Fonts (on macOS these come from Homebrew casks)
    fonts.fontconfig.enable = true;
    # Hack Nerd Font as the default monospace font for every app of this user.
    xdg.configFile."fontconfig/fonts.conf".source = ../dotfiles/linux/fontconfig/fonts.conf;

    # Flatpak: for GUI apps with no nixpkgs package and no squashfs AppImage.
    # hosts/desktop-common.nix's services.flatpak.enable provides the portal units,
    # D-Bus activation and the flatpak binary itself.
    services.flatpak = {
      enable = true;
      remotes = lib.mkOptionDefault [
        { name = "flathub"; location = "https://flathub.org/repo/flathub.flatpakrepo"; }
      ];
      packages = [
        # ProtonPlus only ships a DwarFS-packed AppImage, which nixpkgs'
        # appimageTools can't extract (squashfs only).
        "com.vysp3r.ProtonPlus"

        # Lutris. Steam itself is native (programs.steam in hosts/desktop-common.nix).
        "net.lutris.Lutris"
      ];
    };

    home.packages = [
      pkgs.nerd-fonts.hack
      pkgs.nerd-fonts.fira-code
      pkgs.hack-font
      pkgs.fira-code

      # Needed for Neovim's clipboard = "unnamedplus" under Wayland
      pkgs.wl-clipboard

      # Claude Code CLI.
      pkgs.claude-code

      # xAI Grok coding agent CLI.
      pkgs.grok-build

      # Homebrew brews / CLI casks on macOS
      pkgs.dart

      # GUI apps with no official AppImage. (Apps that do ship one are
      # pinned in ./appimages.)
      # Browsers
      pkgs.firefox
      pkgs.firefox-devedition
      pkgs.google-chrome
      pkgs.microsoft-edge

      # Communication
      pkgs.discord
      pkgs.element-desktop
      pkgs.jami
      pkgs.signal-desktop
      pkgs.slack
      pkgs.telegram-desktop

      # Development
      pkgs.podman-desktop
      pkgs.code-cursor
      pkgs.vscode
      pkgs.zed-editor

      # Productivity
      pkgs.libreoffice # its AppImages are unofficial builds
      pkgs.obs-studio
      pkgs.vlc
      pkgs.dropbox
    ];

    # Not managed here:
    # - 1Password, Keybase, Steam: system-level installs in
    #   hosts/desktop-common.nix (browser integration, polkit, FUSE, udev
    #   rules need that layer, not home-manager).
    # - No Linux build at all: UTM, CodeRunner, Rectangle, Alfred, AppCleaner,
    #   BetterDisplay, DaisyDisk, Office, Acrobat Reader, Google Drive,
    #   Perplexity, Gemini, Grok, Twist, Vorssaint, OpenLogi, OpenVPN Connect
    #   (use openvpn3 instead).
  };
}
