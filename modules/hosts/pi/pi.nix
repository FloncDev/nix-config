{ inputs, ... }:
{
  flake.nixosConfigurations = inputs.self.lib.mkNixos "aarch64-linux" "pi";

  # Raspberry Pi 4: AdGuard Home DNS + Tailscale subnet router (emergency way
  # into the LAN). Installed by flashing the SD image, see add-pi.md.
  flake.modules.nixos.pi =
    {
      pkgs,
      lib,
      modulesPath,
      ...
    }:
    {
      imports = [
        (modulesPath + "/installer/sd-card/sd-image-aarch64.nix")
      ]
      ++ (with inputs.self.modules.nixos; [
        default
        tailscale

        flonc

        # Services
        adguardhome
      ]);

      networking.hostName = "pi";

      # Mainline LTS kernel supports the Pi 4 and is in cache.nixos.org, so
      # nothing has to be compiled under emulation.
      boot.kernelPackages = pkgs.linuxPackages;
      # The sd-image profile enables ZFS; not needed here.
      boot.supportedFilesystems.zfs = lib.mkForce false;

      sdImage.compressImage = false;

      virtualisation.podman.enable = lib.mkForce false;

      # Static IP on the Pi itself so it does not depend on the router's DHCP.
      # The shared networking module sets public nameservers, so the Pi never
      # resolves through its own AdGuard.
      networking = {
        networkmanager.enable = lib.mkForce false;
        useDHCP = false;
        interfaces.eth0.ipv4.addresses = [
          {
            address = "192.168.0.5";
            prefixLength = 24;
          }
        ];
        defaultGateway = "192.168.0.1";
      };

      # subnet means home LAN can be reached via pi just incase...
      services.tailscale = {
        useRoutingFeatures = "server";
        extraSetFlags = [
          "--advertise-routes=192.168.0.0/24"
          "--accept-dns=false"
        ];
      };

      # Don't kill SD card too quick
      # TODO: buy some spares
      services.journald.settings.Journal.SystemMaxUse = "100M";
      zramSwap.enable = true;
      nix.gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 14d";
      };

      users.users.flonc.openssh.authorizedKeys.keys = builtins.attrValues inputs.self.lib.sshKeys;
      users.users.root.openssh.authorizedKeys.keys = builtins.attrValues inputs.self.lib.sshKeys;

      # Dedicated age key, copied onto the SD card before first boot.
      sops.age.sshKeyPaths = lib.mkForce [ ];
      sops.gnupg.sshKeyPaths = lib.mkForce [ ];
      sops.age.keyFile = "/var/lib/sops-nix/key.txt";
    };
}
