{ config, lib, pkgs, ... }:

{
  services.jellyfin = {
    enable = true;
  };

  # TODO: only allow authorised users
  networking.firewall.allowedTCPPorts = [ 8002 ];
}
