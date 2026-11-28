{ inputs, ... }:
{
  flake.modules.homeManager.minimal =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      home.homeDirectory =
        if pkgs.stdenv.hostPlatform.isDarwin then
          (lib.mkForce "/Users/${config.home.username}")
        else
          "/home/${config.home.username}";

      home.stateVersion = "25.05";

    };
}
