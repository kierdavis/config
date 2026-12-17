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
    maxJobs = 1;
    speedFactor = 12;
    supportedFeatures = ["kvm"];
  }];

  fileSystems."/haunt" = {
    device = "${hauntAddr}:/";
    fsType = "nfs";
    options = ["nfsvers=4" "soft" "timeo=100"];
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
