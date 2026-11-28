{ inputs, ... }:
{
  flake-file.inputs.sysc = {
    url = "github:Nomadcxx/sysc-greet";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.nixos.sysc =
    { lib, pkgs, ... }:
    let
      syscPackage = inputs.sysc.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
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
      environment.etc."greetd/hyprland-greeter-config.lua".source = lib.mkForce (
        pkgs.runCommandLocal "hyprland-greeter-config.lua" { } ''
          cat ${./greeter-monitors.lua} \
              ${syscPackage}/etc/greetd/hyprland-greeter-config.lua > $out
        ''
      );
    };
}
