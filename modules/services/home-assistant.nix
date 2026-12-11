{
  flake.modules.nixos.home-assistant = { config, ... }: {
    virtualisation.oci-containers = {
      backend = "docker";
      containers.home-assistant = {
        image = "ghcr.io/home-assistant/home-assistant:stable";
        volumes = [
          "/var/lib/home-assistant:/config"
          "/etc/localtime:/etc/localtime:ro"
          "/run/dbus:/run/dbus:ro" # Bluetooth
        ];
        extraOptions = [ "--network=host" ];
        environment.TZ = "Europe/London";
      };
    };

    # Voice proccessing
    services.wyoming = {
      faster-whisper.servers.main = {
        enable = true;
        uri = "tcp://127.0.0.1:10300";
        model = "base-int8";
        language = "en";
        device = "cpu";
        beamSize = 1;
        extraArgs = [
          "--cpu-threads"
          "2"
          "--hass-api"
          "http://127.0.0.1:8123/api"
        ];
      };

      piper.servers.main = {
        enable = true;
        uri = "tcp://127.0.0.1:10200";
        voice = "en_GB-alba-medium";
      };
    };

    systemd.services.wyoming-faster-whisper-main = {
      serviceConfig.LoadCredential = [
        "hass-token:${config.sops.secrets.ha_key.path}"
      ];
      environment.WYO_WHISPER_HASS_TOKEN_FILE = "%d/hass-token";
    };

    systemd.tmpfiles.rules = [ "d /var/lib/home-assistant 0750 root root -" ];

    networking.firewall.allowedTCPPorts = [ 8123 ];
  };
}
