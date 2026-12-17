{ config, pkgs, lib, ... }:

{
  services.tailscale = {
    enable = true;
    port = 41614;
    extraUpFlags = [
      "--accept-dns=false"
      "--accept-routes=true"
    ];
  };

  networking.firewall.allowedUDPPorts = [config.services.tailscale.port];
}
