{ pkgs, ... }:
let
  settings = import ./settings.nix;
in
{
  imports = [
    ./hardware-configuration.nix
    ../../profiles/relay-base.nix
    ../../users/users.nix
  ];

  networking.hostName = settings.hostName;

  # Docker must resolve the registry even when Pi-hole isn't running yet.
  networking.resolvconf.extraConfig = "append_nameservers='192.168.69.1'";
  systemd.services.homelab-pihole = {
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
  };

  # The onboard I219 (e1000e, 8086:15bd) fails PHY init on 6.18 with PCIe
  # ASPM enabled ("probe with driver e1000e failed with error -2").
  boot.kernelParams = [ "pcie_aspm=off" ];

  services.homelabPihole.nebulaSync.enable = settings.piholeNebulaSyncLeader;

  networking.firewall = {
    trustedInterfaces = settings.firewall.trustedInterfaces;
  };

  system.autoUpgrade = {
    flake = "github:bartilg/nix-relay-server#${settings.hostName}";
    dates = settings.autoUpgradeDates;
  };
  system.stateVersion = "26.05";
}
