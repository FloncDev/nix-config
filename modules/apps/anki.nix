{ ... }:
{
  flake.modules.nixos.anki = { config, ... }: {
    sops.secrets = {
      anki_username.owner = config.users.users.flonc.name;
      anki_sync_key.owner = config.users.users.flonc.name;
    };

    home-manager.sharedModules = [
      {
        programs.anki.profiles.main.sync = {
          usernameFile = config.sops.secrets.anki_username.path;
          keyFile = config.sops.secrets.anki_sync_key.path;
        };
      }
    ];
  };

  flake.modules.homeManager.anki = { pkgs, ... }: {
    programs.anki = {
      enable = true;

      addons = with pkgs.ankiAddons; [
        (anki-connect.withConfig {
          config = {
            webBindAddress = "127.0.0.1";
            webBindPort = 8765;
          };
        })
        yomichan-forvo-server
        ajt-card-management
        fsrs4anki-helper
        review-heatmap
        advanced-browser
      ];

      profiles.main = {
        default = true;
        sync = {
          autoSync = true;
          syncMedia = true;
        };
      };
    };
  };
}
