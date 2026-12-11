{ inputs, ... }:
{
  flake.modules.nixos.boot =
    { pkgs, ... }:
    {
      boot = {
        loader = {
          systemd-boot.enable = true;
        };

        kernelPackages = pkgs.linuxPackages_latest;

        kernel.sysctl."kernel.sysrq" = 176;

        blacklistedKernelModules = [ "nouveau" ];
      };
    };
}
