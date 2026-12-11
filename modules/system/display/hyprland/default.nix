{ inputs, ... }:
{
  flake-file.inputs = {
    rose-pine-hyprcursor = {
      url = "github:ndom91/rose-pine-hyprcursor";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  flake.modules.nixos.hyprland =
    { pkgs, ... }:
    {
      home-manager.sharedModules = [
        inputs.self.modules.homeManager.hyprland
      ];

      programs.hyprland = {
        enable = true;
        withUWSM = true;
      };

      environment.systemPackages = with pkgs; [
        inputs.rose-pine-hyprcursor.packages.${stdenv.hostPlatform.system}.default
        libnotify
        xdg-desktop-portal
        xdg-desktop-portal-hyprland
      ];
    };

  flake.modules.homeManager.hyprland =
    { pkgs, config, ... }:
    {
      imports = with inputs.self.modules.homeManager; [
        mako
        # hyprpaper -- currently just running with a black wallpaper
        waybar
        update-check
      ];

      xdg.configFile."hypr/hyprland.lua".source =
        config.lib.file.mkOutOfStoreSymlink "/etc/nixos/modules/system/display/hyprland/hyprland.lua";

      wayland.windowManager.hyprland = {
        enable = true;
        xwayland.enable = true;
        configType = "lua";
      };

      services.playerctld.enable = true;

      # TODO: Nice rofi config :)
      programs.rofi.enable = true;

      home.packages = with pkgs; [
        hyprshot
        playerctl
      ];
    };
}
