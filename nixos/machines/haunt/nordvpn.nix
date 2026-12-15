{ config, lib, pkgs, ... }:

let
  routeTable = 11;

in {
  options = with lib.types; {
    nordvpn.outboundRoutes = lib.mkOption {
      type = attrsOf (submodule {
        options = {
          sourceUid = lib.mkOption {
            type = int;
          };
          excludeTCPSourcePorts = lib.mkOption {
            type = listOf int;
            default = [];
          };
        };
      });
      default = [];
    };
  };

  config = {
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

    systemd.services.nordvpn-routing = let
      mkScript = addOrDel: lib.concatStringsSep "\n" (
        lib.mapAttrsToList (
          _: route: let
            uidrange = "${builtins.toString route.sourceUid}-${builtins.toString route.sourceUid}";
          in lib.concatStringsSep "\n" (
            ["${pkgs.iproute2}/bin/ip rule ${addOrDel} uidrange ${uidrange} lookup ${builtins.toString routeTable}"]
            ++ builtins.map (srcPort: "${pkgs.iproute2}/bin/ip rule ${addOrDel} uidrange ${uidrange} sport ${builtins.toString srcPort} lookup main") route.excludeTCPSourcePorts
          )
        ) config.nordvpn.outboundRoutes
      );
    in {
      after = ["network-pre.target"];
      script = mkScript "add";
      preStop = mkScript "del";
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
    };
    systemd.services.openvpn-nordvpn.wants = ["nordvpn-routing.service"];

    networking.nftables.tables.nordvpn = let
      dispatchRules = lib.concatStringsSep "\n" (
        lib.mapAttrsToList (
          routeName: route: "  meta skuid ${builtins.toString route.sourceUid} counter jump filter-output-${routeName}"
        ) config.nordvpn.outboundRoutes
      );
      chains = lib.concatStringsSep "\n" (
        lib.mapAttrsToList (
          routeName: route: ''
            chain filter-output-${routeName} {
              tcp sport { ${lib.concatMapStringsSep ", " builtins.toString route.excludeTCPSourcePorts} } counter accept
              oifname "nordvpn" counter accept
              meta nfproto ipv6 drop
              counter log prefix "DROP(${routeName}): " drop
            }
          ''
        ) config.nordvpn.outboundRoutes
      );
    in {
      family = "inet";
      content = ''
        chain filter-output {
          type filter hook output priority filter; policy accept;
        ${dispatchRules}
        }
        ${chains}
      '';
    };
  };
}
