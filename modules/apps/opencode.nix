{ inputs, ... }:
{
  # Cloudflare's agent skills, pinned through flake.lock
  flake-file.inputs.cloudflare-skills = {
    url = "github:cloudflare/skills";
    flake = false;
  };

  flake.modules.homeManager.opencode =
    {
      pkgs,
      lib,
      osConfig,
      ...
    }:
    let
      cfSkillsDir = "${inputs.cloudflare-skills}/skills";
    in
    {
      home.packages = with pkgs; [
        claude-code # Needed for auth
      ];

      programs.opencode = {
        enable = true;

        settings = {
          plugins = [
            "@slkiser/opencode-quota"
          ];

          mcp.servers = {
            # Cloudflare API MCP server (Code Mode). Sign in with /mcps.
            cloudflare = {
              type = "remote";
              url = "https://mcp.cloudflare.com/mcp";
              pool = true; # share one connection across projects
            };

            # Home Assistant's built-in "Model Context Protocol Server" integration.
            # Auth uses the ha_key sops token, read at runtime so it never
            # enters the store. Only on NixOS hosts with sops (not darwin).
            home-assistant = lib.mkIf (osConfig ? sops) {
              type = "remote";
              url = "http://denshi:8123/api/mcp";
              oauth = false;
              headers.Authorization = "Bearer {file:${osConfig.sops.secrets.ha_key.path}}";
              pool = true;
            };
          };

          # Plan mode may also edit the nixos-config skill docs.
          agents.plan.permissions = [
            {
              action = "edit";
              resource = "~/.config/opencode/skills/nixos-config/*";
              effect = "allow";
            }
          ];
        };

        # One link per skill. A single path here would replace the whole
        # skills directory and hide the hand-written nixos-config skill.
        skills = lib.mapAttrs (name: _: "${cfSkillsDir}/${name}") (
          lib.filterAttrs (_: type: type == "directory") (builtins.readDir cfSkillsDir)
        );
      };
    };
}
