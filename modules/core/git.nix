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

        includes = [
          {
            condition = "gitdir:~/Uni/";
            path = "~/gitconfig.uni";
          }
        ];
      };

      home.packages = with pkgs; [
        gh
      ];
    };
}
