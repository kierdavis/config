{ config, lib, pkgs, ... }:

let
  # Uses tailscale DNS lookup
  nixBuildServerAddr = "haunt";
  nfsServerAddr = "haunt";
in

{
  nix.distributedBuilds = true;
  nix.buildMachines = [{
    sshUser = "nixremotebuild";
    hostName = nixBuildServerAddr;
    systems = ["x86_64-linux" "i686-linux"];
    maxJobs = 1;
    speedFactor = 12;
    supportedFeatures = ["kvm"];
  }];

  fileSystems."/haunt" = {
    device = "${nfsServerAddr}:/";
    fsType = "nfs";
    options = [
      "nfsvers=4"
      "soft"
      "timeo=100"
      "x-systemd.after=network.target"
      "x-systemd.after=network-online.target"
      "x-systemd.after=remote-fs-pre.target"
      "x-systemd.before=remote-fs.target"
      "x-systemd.requires=tailscaled.service" # implies After=tailscaled.service
      "x-systemd.requires=tailscale-online.service" # implies After=tailscale-online.service
      "x-systemd.required-by=remote-fs.target"
    ];
  };

  # backwards compatiblity until skaia is retired
  fileSystems."/net/skaia/tfstate" = {
    device = "/haunt/tfstate";
    fsType = "none";
    options = [
      "bind"
      "x-systemd.after=remote-fs-pre.target"
      "x-systemd.before=remote-fs.target"
      "x-systemd.required-by=remote-fs.target"
    ];
  };
}
