{ config, lib, pkgs, ... }:

{
  services.paperless = {
    enable = true;
    #configureTika = true;
    # TODO: only allow authorised users
    address = "0.0.0.0";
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

  # TODO: only allow authorised users
  networking.firewall.allowedTCPPorts = [ config.services.paperless.port ];
}
