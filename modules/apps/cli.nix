{ self, ... }:
{
  flake.modules.homeManager.cli =
    { pkgs, ... }:
    {
      imports = with self.modules.homeManager; [
        yazi
      ];

      programs.fish = {
        shellAliases = {
          neofetch = "fastfetch";
          cat = "bat";
        };
      };

      programs.direnv = {
        enable = true;
        enableFishIntegration = true;
        nix-direnv.enable = true;
      };

      home.packages = with pkgs; [
        btop
        wget
        fastfetch
        dua
        bat
        jq
        nh
        zip
        unzip
        sshfs
      ];
    };
}
