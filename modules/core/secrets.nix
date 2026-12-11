{ inputs, ... }:
{
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.nixos.secrets =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      imports = [ inputs.sops-nix.nixosModules.sops ];
      environment.systemPackages = with pkgs; [
        sops
        age
        ssh-to-age
      ];

      sops = {
        # age.keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
        age.sshKeyPaths = [ "${config.users.users.flonc.home}/.ssh/id_ed25519" ];
        age.generateKey = false;
        defaultSopsFile = ../../secrets/secrets.yaml;
        validateSopsFiles = true;
        secrets =
          (lib.mapAttrs (
            name: value: {
              owner = config.users.users.flonc.name;
            }
          ))
            {
              "wakatime_api_url" = { };
              "wakatime_api_key" = { };
              "tailscale_auth_key" = { };
              "ipc_client_id" = { };
              "ipc_client_secret" = { };
              "cloudflare_denshi" = { };
              "ntfy_token" = { };
              "ntfy_password_hash" = { };
              "ha_key" = { };
            };
      };
    };
}
