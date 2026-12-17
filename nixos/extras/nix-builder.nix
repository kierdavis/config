{ config, lib, pkgs, ... }:

{
  users.groups.nixremotebuild = {};
  users.users.nixremotebuild = {
    createHome = false;
    description = "nix remote build";
    group = "nixremotebuild";
    home = "/var/empty";
    isNormalUser = true;
    name = "nixremotebuild";
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIILb8QuL0O0ilQhXI7o0K2eJPE0mtCOa5ZYKUvqvz/zQ root@coloris"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIM5ghhYJX+BXYvAypdqPIRqQOdud7/f1SHHUn43iID9 root@saelli"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPNqKki/RYhsaLTAurDFmJeUSuIH26PiLZsn5INAvg09 root@haunt"
    ];
    useDefaultShell = true;
  };
  # Because https://github.com/NixOS/nix/issues/2789
  nix.settings.extra-trusted-users = [ "nixremotebuild" ];
}
