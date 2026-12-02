{
  flake.modules.nixos.ntfy = { config, ... }: {
    services.ntfy-sh = {
      enable = true;
      settings = {
        base-url = "https://ntfy.flonc.dev";
        behind-proxy = true;
        # listen-http = "127.0.0.1:2586";

        # Make private
        auth-file = "/var/lib/ntfy-sh/user.db";
        auth-default-access = "deny-all";
        enable-signup = false;
      };

      environmentFile = config.sops.templates."ntfy.env".path;
    };

    sops.templates."ntfy.env" = {
      content = ''
        NTFY_AUTH_USERS="flonc:${config.sops.placeholder.ntfy_password_hash}:admin"
        NTFY_AUTH_TOKENS="flonc:${config.sops.placeholder.ntfy_token}"
      '';
      restartUnits = [ "ntfy-sh.service" ];
    };
  };
}
