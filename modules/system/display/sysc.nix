{ inputs, ... }:
{
  flake-file.inputs.sysc = {
    url = "github:Nomadcxx/sysc-greet";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.nixos.sysc =
    { lib, ... }:
    {
      imports = [
        inputs.sysc.nixosModules.default
      ];

      nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "sysc-greet" ];
      nixpkgs.config.allowUnfree = true;

      services.sysc-greet = {
        enable = true;
        compositor = "hyprland";
      };

      # Use custom config to support monitor setup
      # environment.etc."greetd/hyprland-greeter-config.conf".source =
      #   lib.mkForce ./hyprland-greeter-config.conf;
      environment.etc."greetd/hyprland-greeter-config.lua".source =
        lib.mkForce ./hyprland-greeter-config.lua;
    };
}
