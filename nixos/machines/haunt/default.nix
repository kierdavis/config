{ config, lib, pkgs, ... }:

{
  imports = [
    ../../common
    ../../extras/platform/efi.nix
    ../../extras/nix-builder.nix
  ];

  # High-level configuration used by nixos/common/*.nix.
  machine = {
    name = "haunt";
    cpu = {
      cores = 12;
      amd = true;
    };
  };

  # Filesystems.
  boot.zfs.extraPools = ["haunt" "haunthdd"];
  boot.zfs.devNodes = "/dev/disk/by-id";
  fileSystems."/" = {
    device = "haunt/root";
    fsType = "zfs";
    options = ["zfsutil"];
  };
  fileSystems."/nix" = {
    device = "haunt/nix";
    fsType = "zfs";
    options = ["zfsutil"];
  };
  fileSystems."/home" = {
    device = "haunt/home";
    fsType = "zfs";
    options = ["zfsutil"];
  };
  fileSystems."/haunt/torrents/ssd" = {
    device = "haunt/torrents";
    fsType = "zfs";
    options = ["zfsutil"];
  };
  fileSystems."/haunt/torrents/hdd" = {
    device = "haunthdd/torrents";
    fsType = "zfs";
    options = ["zfsutil"];
  };
  fileSystems.efi.device = "/dev/disk/by-uuid/B5B9-C357";

  # The NixOS release to be compatible with for stateful data such as databases.
  system.stateVersion = "26.11";

  nix.settings.max-jobs = 4;

  # Networking.
  #networking.wireless.interfaces = [ "wlp3s0" ]; # TODO
  #networking.networkmanager.enable = true; # TODO

  # Make sure to generate a new ID using:
  #   head -c4 /dev/urandom | od -A none -t x4
  # if this config is used as a reference for a new host!
  networking.hostId = "25c29676";

  # From nixos-generate-config.
  boot.initrd.availableKernelModules = [ "ahci" "xhci_pci" "usb_storage" "usbhid" "sd_mod" ];

  hardware.firmware = with pkgs; [ linux-firmware ];  # wifi driver
}
