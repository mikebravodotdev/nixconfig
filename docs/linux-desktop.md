# Linux desktop: NixOS + KDE Plasma

This repo is the authority for the Linux machines. They run NixOS
(`nixosConfigurations.bigGuy`, `nixosConfigurations.myVictus`) with the stock
KDE Plasma desktop, logging in through SDDM. The system layer is shared in
`hosts/desktop-common.nix`; AMD CPU/GPU settings are in `hosts/amd-common.nix`;
each machine's own bits are in `hosts/<name>/`. Home-manager runs as a NixOS
module and reuses `home/` unchanged, the same files the Macs use.

The earlier Hyprland + Quickshell desktop (and the Omarchy theme input) was
removed. It is all in git history: `git log -- dotfiles/linux home/desktop.nix`.

## What comes from where

| Piece | Source |
|---|---|
| Plasma, SDDM, audio, Bluetooth, Steam, Flatpak, 1Password, Keybase, Podman, Ollama | `hosts/desktop-common.nix` (system level: session, PAM, udev, polkit) |
| AMD microcode, amdgpu, 32-bit graphics, power profiles | `hosts/amd-common.nix` |
| git, curl, wget, neovim (system-wide, for root and the first rebuild) | `hosts/desktop-common.nix` |
| Fonts, GUI apps, Flatpaks (ProtonPlus, Lutris), AppImages | `home/linux.nix`, `home/appimages/` |
| Shell, prompt, Ghostty, nixvim | `home/default.nix`, `home/shell.nix`, `home/neovim.nix` (shared with macOS) |

## Setting up a fresh machine

1. Install NixOS from the **KDE Plasma graphical ISO** (UEFI, systemd-boot). Use the
   same username as `username` in `flake.nix`. Encrypt the disk if you want.
2. Reboot into the install, connect to the network, open a terminal.
3. Get the repo. git isn't installed yet, so use a temporary shell:
   ```sh
   mkdir -p ~/Code && cd ~/Code
   nix-shell -p git --run "git clone <your-repo-url> nixconfig"
   cd nixconfig
   ```
4. Replace this machine's hardware file with the one the installer generated.
   Disk UUIDs differ after every reinstall, so the committed file will not boot
   a fresh install:
   ```sh
   nixos-generate-config --show-hardware-config > hosts/bigGuy/hardware-configuration.nix
   ```
   Then edit that file and add `../amd-common.nix` to its `imports` list.
   Flakes only see tracked files, so stage it: `git add hosts/bigGuy/hardware-configuration.nix`
5. Check the state version and copy it into `hosts/bigGuy/default.nix`:
   ```sh
   grep stateVersion /etc/nixos/configuration.nix
   ```
6. Build and switch:
   ```sh
   sudo nixos-rebuild switch --flake .#bigGuy
   ```
   If you get an "experimental feature" error, add
   `--option experimental-features "nix-command flakes"` to that command.
7. Reboot, log in through SDDM, sign back in to 1Password, Keybase and Steam
   (those are not part of the repo), then commit the new hardware file.

For another machine, see `hosts/myVictus/INSTALL.md`.

## Gaming (Steam, Lutris, ProtonPlus)

Steam is native (`programs.steam` in `hosts/desktop-common.nix`, with the udev
rules from `hardware.steam-hardware`). Lutris and ProtonPlus are Flatpaks
(`home/linux.nix`); `services.flatpak.enable` provides the portal units,
D-Bus activation and the `flatpak` binary they need. AMD GPUs use Mesa RADV, so
no driver setup is needed beyond `hosts/amd-common.nix`.

## Not yet checked on the Plasma setup

Written without a build available, so the first rebuild on the real machine is
the test: SDDM login, Steam launching a Proton game, Flatpak apps appearing in
the app launcher, and whether variable refresh rate needs enabling in System Settings > Display for the OLED monitor.
