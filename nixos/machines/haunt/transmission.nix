{ config, lib, pkgs, ... }:

let
  port = 8001;

  # When an NFS client operates as uid 70, its packets end up with skuid=70 too meaning they get caught in our filter.
  # So also allow outbound packets from the NFS port.
  nfsPort = 2049;

  routeTable = 11;
  uidStr = builtins.toString config.ids.uids.transmission;

in {
  services.openvpn.servers.nordvpn = let
    configFile = pkgs.fetchurl {
      url = "https://downloads.nordcdn.com/configs/files/ovpn_tcp/servers/uk2573.nordvpn.com.tcp_2.6.ovpn";
      hash = "sha256-fZVgU9PUlibhBIb6U7MBOdJIUODtDq1x9VVFKUCn6LA=";
    };
    routeUp = pkgs.writeShellScript "nordvpn-route-up" ''
      ${pkgs.iproute2}/bin/ip route add default via $route_vpn_gateway dev $dev table ${builtins.toString routeTable}
    '';
  in {
    config = ''
      config ${configFile}
      dev nordvpn
      dev-type tun
      route-noexec
      route-up ${routeUp}
    '';
    authUserPass = "/etc/nixos-secrets/nordvpn-auth";
    down = ''
      ip route flush table ${builtins.toString routeTable}
    '';
  };

  systemd.services.transmission-routing = {
    after = ["network-pre.target"];
    script = ''
      ${pkgs.iproute2}/bin/ip rule add uidrange ${uidStr}-${uidStr} lookup ${builtins.toString routeTable}
      ${pkgs.iproute2}/bin/ip rule add uidrange ${uidStr}-${uidStr} sport ${builtins.toString nfsPort} lookup main
      ${pkgs.iproute2}/bin/ip rule add uidrange ${uidStr}-${uidStr} sport ${builtins.toString port} lookup main
    '';
    preStop = ''
      ${pkgs.iproute2}/bin/ip rule del uidrange ${uidStr}-${uidStr} lookup ${builtins.toString routeTable}
      ${pkgs.iproute2}/bin/ip rule del uidrange ${uidStr}-${uidStr} sport ${builtins.toString nfsPort} lookup main
      ${pkgs.iproute2}/bin/ip rule del uidrange ${uidStr}-${uidStr} sport ${builtins.toString port} lookup main
    '';
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
  };

  fileSystems."/var/lib/transmission/.config/transmission-daemon" = {
    device = "/haunt/transmission-state";
    fsType = "none";
    options = ["bind"];
  };

  services.transmission = {
    enable = true;
    home = "/var/lib/transmission";
    settings = {
      rpc-bind-address = "0.0.0.0";
      rpc-port = port;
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
    wants = ["transmission-routing.service"];
    serviceConfig.BindPaths = ["/haunt/torrents"];
  };

  networking.nftables.tables.transmission = {
    family = "inet";
    content = ''
      chain filter {
        type filter hook output priority filter; policy accept;
        meta skuid ${uidStr} oifname "nordvpn" counter accept
        meta skuid ${uidStr} tcp sport ${builtins.toString port} counter accept
        meta skuid ${uidStr} tcp sport ${builtins.toString nfsPort} counter accept
        meta skuid ${uidStr} meta nfproto ipv6 counter drop
        meta skuid ${uidStr} counter log prefix "DROP(transmission output): " drop
      }
    '';
  };

  # TODO: only allow authorised users
  networking.firewall.allowedTCPPorts = [ config.services.transmission.settings.rpc-port ];
}
