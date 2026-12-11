{ inputs, ... }:
{
  flake.modules.nixos.steam =
    { pkgs, ... }:
    {
      home-manager.sharedModules = [ inputs.self.modules.homeManager.steam ];

      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
        protontricks.enable = true;
        extraCompatPackages = with pkgs; [
          proton-ge-bin
        ];
      };

      programs.gamescope.enable = true;

      environment.systemPackages = with pkgs; [
        # protonplus
        umu-launcher
      ];
    };

  flake.modules.homeManager.steam = {
    programs.mangohud.enable = true;
  };
}
