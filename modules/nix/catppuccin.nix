{ inputs, ... }:
{
  flake-file.inputs = {
    catppuccin.url = "github:catppuccin/nix";
  };

  flake.modules.nixos.catppuccin = {
    imports = [
      inputs.catppuccin.nixosModules.catppuccin
    ];

    # Enable for nixos aswell
    catppuccin = {
      enable = true;
      autoEnable = true;
    };

    home-manager.sharedModules = [
      inputs.catppuccin.homeModules.catppuccin
      {
        catppuccin = {
          enable = true;
          autoEnable = true;
          flavor = "mocha";
          nvim.enable = false;
        };
      }
    ];
  };
}
