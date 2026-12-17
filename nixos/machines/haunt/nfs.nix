{ config, lib, pkgs, ... }:

let
  clients = [
    # TODO: use tailscale
    "192.168.178.4" # coloris
    "192.168.178.129" # saelli (wlan)
    # TODO: remove once skaia decommed
    #"192.168.178.233" # serket
    #"192.168.178.235" # vantas
    #"192.168.178.236" # pyrope
  ];

  forEachClient = options: builtins.listToAttrs (builtins.map (client: { name = client; value = options; }) clients);

in {
  services.nfs.server = {
    enable = true;
    exports = {
      # Top-level path (fsid=0):
      "/haunt" = forEachClient ["ro" "fsid=0"];
      # Mountpoints need to have their entries since NFS doesn't cross filesystem boundaries:
      "/haunt/accounts" = forEachClient ["rw" "nohide"];
      "/haunt/documents" = forEachClient ["rw" "nohide"];
      "/haunt/media/books" = forEachClient ["rw" "nohide"];
      "/haunt/media/music" = forEachClient ["rw" "nohide"];
      "/haunt/media/video-data" = forEachClient ["rw" "nohide"];
      "/haunt/media/video-library" = forEachClient ["rw" "nohide"];
      "/haunt/photography-workspace" = forEachClient ["rw" "nohide"];
      "/haunt/projects" = forEachClient ["rw" "nohide"];
      "/haunt/tfstate" = forEachClient ["rw" "nohide"];
      "/haunt/torrents/hdd" = forEachClient ["ro" "nohide"];
      "/haunt/torrents/meta" = forEachClient ["ro" "nohide"];
      "/haunt/torrents/ssd" = forEachClient ["ro" "nohide"];
    };
  };

  # TODO: only allow authorised users
  networking.firewall.allowedTCPPorts = [ 2049 ];
}
