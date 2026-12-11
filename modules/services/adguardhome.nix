{
  flake.modules.nixos.adguardhome =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      services.adguardhome = {
        enable = true;
        # Maybe let these be changed?
        mutableSettings = false;
        settings = {
          http.address = "0.0.0.0:3000";

          users = [
            {
              name = "flonc";
              password = "$2y$10$jcCwhNkUJxyrWIpUZ2Op2.hAZly0PamdUiNkKdG9q3682essgkz22";
            }
          ];

          dns = {
            bind_hosts = [ "0.0.0.0" ];
            port = 53;
            upstream_dns = [
              "https://dns.quad9.net/dns-query"
              "https://cloudflare-dns.com/dns-query"
            ];
            # Used to resolve the DoH hostnames above.
            bootstrap_dns = [
              "9.9.9.9"
              "1.1.1.1"
            ];
            # Query all upstreams at once and use the fastest answer.
            upstream_mode = "parallel";
            cache_enabled = true;
          };

          filtering = {
            protection_enabled = true;
            filtering_enabled = true;
          };

          filters = [
            {
              enabled = true;
              id = 1;
              name = "AdGuard DNS filter";
              url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_1.txt";
            }
            {
              enabled = true;
              id = 2;
              name = "AdAway Default Blocklist";
              url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_2.txt";
            }
          ];

          # Keep writes to the SD card low.
          querylog.interval = "24h";
          statistics.interval = "24h";
        };
      };

      networking.firewall = {
        allowedTCPPorts = [ 53 ];
        allowedUDPPorts = [ 53 ];
        interfaces.eth0.allowedTCPPorts = [ 3000 ];
        interfaces.tailscale0.allowedTCPPorts = [ 3000 ];
      };
    };
}
