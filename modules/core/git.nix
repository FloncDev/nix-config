{ ... }:
{
  flake.modules.homeManager.git =
    { pkgs, ... }:
    {
      programs.git = {
        enable = true;

        settings = {
          init.defaultBranch = "main";
          credential.helper = "cache";
        };
      };

      home.packages = with pkgs; [
        gh
      ];
    };
}
