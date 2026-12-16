{ config, lib, pkgs, ... }:

let
  clients = [
    # TODO: use tailscale
    "192.168.178.4" # coloris
    # TODO: remove once skaia decommed
    "192.168.178.233" # serket
    "192.168.178.235" # vantas
    "192.168.178.236" # pyrope
  ];

  forEachClient = options: builtins.listToAttrs (builtins.map (client: { name = client; value = options; }) clients);

in {
  services.nfs.server = {
    enable = true;
    exports = {
      # Top-level path (fsid=0):
      "/haunt" = forEachClient ["ro" "fsid=0"];
      # Mountpoints need to have their entries since NFS doesn't cross filesystem boundaries:
      "/haunt/media/video-data" = forEachClient ["rw" "nohide"];
      "/haunt/media/video-library" = forEachClient ["rw" "nohide"];
      "/haunt/photography-workspace" = forEachClient ["rw" "nohide"];
      "/haunt/torrents/hdd" = forEachClient ["ro" "nohide"];
      "/haunt/torrents/ssd" = forEachClient ["ro" "nohide"];
      "/haunt/transmission-state" = forEachClient ["ro" "nohide"];
    };
  };

  # TODO: only allow authorised users
  networking.firewall.allowedTCPPorts = [ 2049 ];
}
