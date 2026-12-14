{ config, lib, pkgs, ... }:

let
  hauntAddr = "192.168.178.2"; # TODO: tailscale
in

{
  nix.distributedBuilds = true;
  nix.buildMachines = [{
    sshUser = "nixremotebuild";
    hostName = hauntAddr;
    sshKey = "/root/.ssh/id_nixremotebuild";
    systems = ["x86_64-linux" "i686-linux"];
    maxJobs = 4;
    speedFactor = 12;
    supportedFeatures = ["kvm"];
  }];
}
