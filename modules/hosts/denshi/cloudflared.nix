{ ... }:
{
  flake.modules.nixos.denshi = { config, ... }: {
    services.cloudflared = {
      enable = true;
      tunnels = {
        "3f058d0f-59b6-407a-ad16-402421c3c2c0" = {
          credentialsFile = config.sops.secrets.cloudflare_denshi.path;
          default = "http_status:404";
          # When adding domains, need to run:
          # cloudflared tunnel route dns denshi <...>.flonc.dev
          ingress = {
            "ntfy.flonc.dev" = "http://localhost:2586";
            "home.flonc.dev" = "http://localhost:8123";
          };
        };
      };
    };
  };
}
