# Most services are not enabled by default, instead they should be enabled per
# server as needed. Here are just some common ones that I expect any servers
# that use this config should use.
# TODO:
# - Move tailscale here?
{ inputs, ... }:
{
  flake.modules.nixos.default-services = {
    imports = with inputs.self.modules.nixos; [
      # Stuff would go here but I can't think of anything rn..
    ];
  };
}
