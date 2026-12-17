{ config, lib, pkgs, ... }:

{
  services.paperless = {
    enable = true;
    #configureTika = true;
    address = "127.0.0.1";
    port = 8003;
    settings = {
      PAPERLESS_AI_ENABLED = false;
      PAPERLESS_CONSUMER_POLLING = 3600; # seconds
      PAPERLESS_OCR_USER_ARGS = builtins.toJSON {
        invalidate_digital_signatures = true;
      };
      #PAPERLESS_REDIS = TODO;
      PAPERLESS_TIME_ZONE = "Europe/London";
    };
  };

  services.tailscale.serve = {
    enable = true;
    services.paperless.endpoints = {
      "tcp:80" = "http://${config.services.paperless.address}:${builtins.toString config.services.paperless.port}";
    };
  };
}
