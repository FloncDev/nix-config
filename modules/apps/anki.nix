{ ... }:
{
  flake.modules.homeManager.anki = { pkgs, ... }: {
    programs.anki = {
      enable = true;
      package = pkgs.anki-bin;

      profiles.main = {
        default = true;
      };

      addons = [ ];
    };
  };
}
