{ config, lib, pkgs, ... }:

{
  services.transmission = {
    enable = true;
    home = "/var/lib/transmission";
    settings = {
      rpc-bind-address = "0.0.0.0";
      rpc-port = 8001;
      rpc-whitelist-enabled = false;
      download-dir = "/haunt/torrents/ssd/default";
      incomplete-dir-enabled = false;
      speed-limit-down-enabled = true;
      speed-limit-down = 1000;
      speed-limit-up-enabled = true;
      speed-limit-up = 500;
      alt-speed-down = 50;
      alt-speed-up = 50;
    };
  };
  systemd.services.transmission = {
    wants = ["openvpn-nordvpn.service" "nordvpn-routing.service"];
    serviceConfig.BindPaths = ["/haunt/torrents"];
  };

  fileSystems."/haunt/torrents/meta" = {
    device = "/var/lib/transmission/.config/transmission-daemon/torrents";
    fsType = "none";
    options = ["bind"];
  };

  nordvpn.outboundRoutes.transmission = {
    sourceUid = config.ids.uids.transmission;
    excludeTCPSourcePorts = [
      config.services.transmission.settings.rpc-port
      # When an NFS client operates as uid 70, its packets end up with skuid=70 too meaning they get caught in our filter.
      # So also allow outbound packets from the NFS port to bypass NordVPN.
      2049
    ];
  };

  # TODO: only allow authorised users
  networking.firewall.allowedTCPPorts = [ config.services.transmission.settings.rpc-port ];
}
