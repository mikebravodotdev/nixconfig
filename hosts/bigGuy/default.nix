# hosts/bigGuy/default.nix
# bigGuy: Ryzen 9 9900X + Radeon RX 7900 desktop on an OLED monitor. The
# desktop itself is in ../desktop-common.nix; this file is only what is
# specific to this machine.

{ ... }:

{
  imports = [ ../desktop-common.nix ./hardware-configuration.nix ];

  networking.hostName = "bigGuy";
  # Set this to what the installer wrote into /etc/nixos/configuration.nix
  # (`grep stateVersion /etc/nixos/configuration.nix`). Not the same thing as
  # the NixOS release you track; leave it alone once the machine is installed.
  system.stateVersion = "26.05";
}
