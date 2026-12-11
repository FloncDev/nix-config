{ ... }:
{
  flake.modules.nixos.ssh = {
    services = {
      openssh = {
        enable = true;
        openFirewall = false; # Keep port 22 closed
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
        };
      };
      # SSH Should hopefully never be exposed, but just in case ;)
      fail2ban.enable = true;
    };

    programs.ssh = {
      extraConfig = "
        Host desktop-lan
          HostName 192.168.0.2
          User flonc

        Host denshi-lan
          HostName 192.168.0.3
          User flonc

        Host home-lan
          HostName 192.168.0.4
          User flonc

        Host pi-lan
          HostName 192.168.0.5
          User flonc
      ";
    };
  };
}
