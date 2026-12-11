{ inputs, ... }:
{
  flake.nixosConfigurations = inputs.self.lib.mkNixos "x86_64-linux" "denshi";

  flake.modules.nixos.denshi =
    { pkgs, lib, ... }:
    {
      imports = with inputs.self.modules.nixos; [
        default
        boot
        disko
        tailscale

        flonc
        catppuccin

        # Services
        ntfy
        glance
        home-assistant
      ];

      networking.hostName = "denshi";

      # Use stable version instead of latest like desktop
      # probably should not have it default? idk thats a later problem
      boot.kernelPackages = lib.mkForce pkgs.linuxPackages;

      virtualisation = {
        podman.enable = lib.mkForce false;
        docker = {
          enable = true;
          enableOnBoot = true;
          autoPrune.enable = true;
        };
      };
      environment.systemPackages = [ pkgs.docker-compose ];

      zramSwap.enable = true;
      services.smartd.enable = true;

      users.users.flonc.openssh.authorizedKeys.keys = builtins.attrValues inputs.self.lib.sshKeys;
      users.users.root.openssh.authorizedKeys.keys = builtins.attrValues inputs.self.lib.sshKeys;

      sops.age.sshKeyPaths = lib.mkForce [ ];
      sops.gnupg.sshKeyPaths = lib.mkForce [ ];
      sops.age.keyFile = "/var/lib/sops-nix/key.txt";
    };
}
