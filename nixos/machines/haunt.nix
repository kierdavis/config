{ config, lib, pkgs, ... }:

{
  imports = [
    ../common
    ../extras/platform/efi.nix
  ];

  # High-level configuration used by nixos/common/*.nix.
  machine = {
    name = "haunt";
    cpu = {
      cores = 32;
    };
  };

  # Filesystems.
  # TODO

  # Networking.
  #networking.wireless.interfaces = [ "wlp3s0" ]; # TODO

  # Make sure to generate a new ID using:
  #   head -c4 /dev/urandom | od -A none -t x4
  # if this config is used as a reference for a new host!
  networking.hostId = "25c29676";

  # From nixos-generate-config.
  #boot.initrd.availableKernelModules = [ "xhci_pci" "ehci_pci" "ahci" "usb_storage" "sd_mod" "rtsx_pci_sdmmc" ]; # TODO

  hardware.firmware = with pkgs; [ linux-firmware ];  # wifi driver
}
