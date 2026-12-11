# Collection of desktop applications.
{ inputs, ... }:
{
  flake.modules.nixos.default-apps =
    { pkgs, ... }:
    {
      imports = with inputs.self.modules.nixos; [
        nord
        wakatime
        headsetcontrol
        distrobox
        anki
      ];

      home-manager.sharedModules = with inputs.self.modules.homeManager; [
        default-apps
      ];

    };

  flake.modules.darwin.default-apps =
    { pkgs, ... }:
    {
      imports = with inputs.self.modules.darwin; [ ];

      environment.systemPackages = with pkgs; [
        raycast
        devenv
      ];

      home-manager.sharedModules = with inputs.self.modules.homeManager; [
        default-apps
      ];
    };

  flake.modules.homeManager.default-apps =
    { pkgs, lib, ... }:
    {
      imports = with inputs.self.modules.homeManager; [
        discord
        # spotify
        anki
        opencode
        {
          home.packages =
            with pkgs;
            [
              # Desktop applications go here
              firefox
              vscode
              zed-editor
              prismlauncher
              obsidian
              mpv
            ]
            ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
              qgis
            ]
            ++ lib.optionals (pkgs.stdenv.hostPlatform.system == "x86_64-linux") [
              chromium
              lunar-client
              pavucontrol
              easyeffects
              # TODO: drop the override once nixpkgs catches up
              (multiviewer-for-f1.overrideAttrs (_: rec {
                version = "2.18.0";
                src = fetchurl {
                  url = "https://releases.multiviewer.app/v/${version}/1/MT9RJ4UDEUWKClJTpoCwJiLc5qN5kisi/multiviewer_${version}_amd64.deb";
                  hash = "sha256-E8taLBIANpi7oVKBvpV84UQgw81/44LtgYTVIzCsjc8=";
                };
              }))
              cider-2
            ];
        }
      ];
    };
}
