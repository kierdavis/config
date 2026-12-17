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

  systemd.services.tailscale-online = {
    requires = ["tailscaled.service"];
    after = ["tailscaled.service"];
    path = with pkgs; [ iproute2 jq ];
    script = ''
      while [ -z "$(ip -j addr show | jq -r '.[]|select(.ifname=="tailscale0")|.addr_info[].local|select(startswith("100."))')" ]; do
        sleep 1
      done
    '';
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      TimeoutStartSec = 30;
    };
  };
}
