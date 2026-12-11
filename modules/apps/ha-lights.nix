{
  flake.modules.nixos.ha-lights =
    { pkgs, config, ... }:
    {
      environment.systemPackages = [
        (pkgs.writeShellApplication {
          name = "ha-toggle";
          runtimeInputs = with pkgs; [
            curl
            libnotify
          ];
          text = ''
            if [ $# -ne 1 ]; then
              echo "usage: ha-toggle <entity_id>" >&2
              exit 1
            fi
            curl -sf -m 5 -X POST \
              -H "Authorization: Bearer $(cat ${config.sops.secrets.ha_key.path})" \
              -H "Content-Type: application/json" \
              -d "{\"entity_id\": \"$1\"}" \
              "http://denshi:8123/api/services/homeassistant/toggle" > /dev/null \
              || notify-send -u critical "Home Assistant" "Failed to toggle $1"
          '';
        })
      ];
    };
}
