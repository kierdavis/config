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
    ];
    useDefaultShell = true;
  };
  # Because https://github.com/NixOS/nix/issues/2789
  nix.settings.extra-trusted-users = [ "nixremotebuild" ];
}
