{ config, lib, pkgs, ... }:

{
  imports = [
    ../../common
    ../../extras/platform/efi.nix
    ../../extras/nix-builder.nix
    ./git.nix
    ./jellyfin.nix
    ./nfs.nix
    ./nordvpn.nix
    ./paperless.nix
    ./transmission.nix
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
  fileSystems = let
    zfs = device: { inherit device; fsType = "zfs"; options = ["zfsutil"]; };
  in {
    "/" = zfs "haunt/root";
    "/nix" = zfs "haunt/nix";
    "/home" = zfs "haunt/home";
    "/haunt/accounts" = zfs "haunt/accounts";
    "/haunt/documents" = zfs "haunt/documents";
    "/haunt/media/books" = zfs "haunt/media/books";
    "/haunt/media/music" = zfs "haunt/media/music";
    "/haunt/media/video-data" = zfs "haunt/media/video-data";
    "/haunt/media/video-library" = zfs "haunt/media/video-library";
    "/haunt/photography-workspace" = zfs "haunt/photography-workspace";
    "/haunt/projects" = zfs "haunt/projects";
    "/haunt/tfstate" = zfs "haunt/tfstate";
    "/haunt/torrents/hdd" = zfs "haunthdd/torrents";
    "/haunt/torrents/ssd" = zfs "haunt/torrents";
    "/var/lib/git-server" = zfs "haunt/services/git";
    "/var/lib/jellyfin" = zfs "haunt/services/jellyfin";
    "/var/lib/paperless" = zfs "haunt/services/paperless";
    "/var/lib/transmission" = zfs "haunt/services/transmission";
    efi.device = "/dev/disk/by-uuid/B5B9-C357";
  };
  swapDevices = [
    { device = "/dev/disk/by-id/ata-MTFDDAK2T0TBN-1AR1ZABHA_UGXWT01ZRCNAHP-part2"; }
    { device = "/dev/disk/by-id/ata-Samsung_SSD_860_PRO_2TB_S42KNF0M201928K-part2"; }
    { device = "/dev/disk/by-id/ata-SanDisk_SSD_PLUS_2000GB_2503574A0Y09-part2"; }
    { device = "/dev/disk/by-id/ata-SanDisk_SSD_PLUS_2000GB_2503574A1215-part2"; }
    { device = "/dev/disk/by-id/ata-SanDisk_SSD_PLUS_2000GB_2503574A1X04-part2"; }
  ];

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
