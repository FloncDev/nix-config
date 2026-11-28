{ inputs, ... }:
{
  # TODO: All stuff for an actual nixos system
  flake.modules.nixos.boot =
    { pkgs, ... }:
    {
      # boot.loader.systemd-boot.enable = true;
      boot = {
        loader = {
          systemd-boot.enable = true;
          ## Defined in minimal.nix
          # efi.canTouchEfiVariables = true;
        };

        kernelPackages = pkgs.linuxPackages_latest;

        kernel.sysctl."kernel.sysrq" = 176;

        blacklistedKernelModules = [ "nouveau" ];
      };
    };
}
