{ config, lib, pkgs, ... }:

let
  hauntAddr = "192.168.178.2"; # TODO: tailscale
in

{
  nix.distributedBuilds = true;
  nix.buildMachines = [{
    sshUser = "nixremotebuild";
    hostName = hauntAddr;
    systems = ["x86_64-linux" "i686-linux"];
    maxJobs = 4;
    speedFactor = 12;
    supportedFeatures = ["kvm"];
  }];

  fileSystems = lib.mapAttrs (path: options: {
    device = "${hauntAddr}:${lib.removePrefix "/haunt" path}";
    fsType = "nfs";
    options = ["nfsvers=4" "soft" "timeo=100"] ++ options;
  }) {
    "/haunt/photography-workspace" = ["rw"];
    "/haunt/torrents" = ["ro"];
    "/haunt/transmission-state" = ["ro"];
  };
}
