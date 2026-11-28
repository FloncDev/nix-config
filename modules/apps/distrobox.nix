{ ... }:
{
  flake.modules.nixos.distrobox =
    {
      pkgs,
      ...
    }:
    {
      environment.systemPackages = [
        pkgs.distrobox
        pkgs.podman
      ];
    };
}
