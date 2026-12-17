{ config, lib, pkgs, ... }:

let
  # Configured in the UI.
  listenAddr = "127.0.0.1";
  listenPort = 8002;

in {
  services.jellyfin.enable = true;

  services.tailscale.serve = {
    enable = true;
    services.jellyfin.endpoints = {
      "tcp:80" = "http://${listenAddr}:${builtins.toString listenPort}";
    };
  };
}
