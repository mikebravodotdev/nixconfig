# hosts/myVictus/default.nix
# myVictus: HP Victus laptop, Ryzen 7 7535HS (Radeon 680M iGPU) + discrete
# Radeon RX 6550M. The desktop is in ../desktop-common.nix; this file is only
# what is specific to this machine.

{ ... }:

{
  imports = [ ../desktop-common.nix ./hardware-configuration.nix ];

  networking.hostName = "myVictus";
  # Set this to the NixOS release you actually install from (the value
  # nixos-generate-config wrote into /etc/nixos/configuration.nix).
  system.stateVersion = "26.05";

  # --- Hybrid graphics (iGPU + dGPU, both amdgpu) --------------------------
  # No PRIME/NVIDIA-style module is needed: both GPUs use the same driver.
  # The iGPU drives the internal panel, and the dGPU wakes (runtime PM) only
  # for apps that ask for it:
  #   DRI_PRIME=1 <app>        run one app on the dGPU
  #   Steam: set a game's launch options to `DRI_PRIME=1 %command%`
  # Plasma renders on the iGPU by default; the dGPU stays asleep unless asked.
  # Right-click an app in the launcher for "Run using Discrete Graphics Processing
  # Unit" (needs switcheroo-control, enabled right below).
  services.switcherooControl.enable = true;

  # --- Laptop power behavior ------------------------------------------------
  # power-profiles-daemon comes from amd-common.nix; upower from desktop-common.
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "suspend";
    HandleLidSwitchDocked = "ignore"; # lid closed with an external monitor
    HandlePowerKey = "suspend";
  };
  services.upower = {
    percentageLow = 15;
    percentageCritical = 7;
    percentageAction = 4;
    criticalPowerAction = "Hibernate";
  };
}
