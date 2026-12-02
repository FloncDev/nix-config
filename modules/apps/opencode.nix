{
  flake.modules.homeManager.opencode = { pkgs, ... }: {
    home.packages = with pkgs; [
      claude-code # Needed for auth
    ];

    programs.opencode = {
      enable = true;
      settings = {
        plugins = [
          "@slkiser/opencode-quota"
        ];
      };
    };
  };
}
