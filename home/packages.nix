# home/packages.nix
# CLI packages for both platforms. Installed per-user via home-manager
# (on macOS they land in /etc/profiles/per-user/<user>/bin).

{ pkgs, lib, cliamp, profile, ... }:

{
  home.packages = [
    pkgs.git
    pkgs.gh
    pkgs.curl
    pkgs.wget
    pkgs.nodejs
    pkgs.starship
    pkgs.eza

    pkgs.nano
    pkgs.python3
    pkgs.sqlite
    pkgs.lua

    # For the Omarchy-ported bash config (../dotfiles/bashrc.sh)
    pkgs.zoxide
    pkgs.fzf
    pkgs.bat
    pkgs.gum
    pkgs.tmux

    # cliamp terminal music player (flake input) + optional runtime deps
    cliamp.packages.${pkgs.stdenv.hostPlatform.system}.default
  ]
  # Heavy / rarely-used on the lean laptop profile
  ++ lib.optionals (profile == "full") [
    pkgs.fish
    pkgs.powershell
    pkgs.ffmpeg
    pkgs.yt-dlp
  ]
  ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
    # GNU userland over macOS's BSD tools (Linux already has these)
    pkgs.coreutils
    pkgs.gnugrep
    pkgs.mas
  ];
  # nvim, vi and vim all come from programs.nixvim (./neovim.nix) — adding
  # pkgs.neovim/pkgs.vim here would collide with its wrappers.
}
