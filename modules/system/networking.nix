{ ... }:
{
  flake.modules.nixos.networking = {
    networking = {
      networkmanager.enable = true;
      nameservers = [
        "8.8.8.8"
        "8.8.4.4"
        "1.1.1.1"
      ];

      firewall = {
        enable = true;
        allowedTCPPorts = [ ];
        allowedUDPPorts = [ ];
      };

      # Stop getting long network interface names
      usePredictableInterfaceNames = false;
    };
  };
}
