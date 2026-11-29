{ inputs, ... }:
{
  flake.nixosConfigurations = inputs.self.lib.mkNixos "x86_64-linux" "denshi";

  flake.modules.nixos.desktop =
    { pkgs, lib, ... }:
    {
      imports = with inputs.self.modules.nixos; [
        default
        boot
        disko
        # TODO: uncomment once secrets are working
        # tailscale

        flonc
      ];

      networking.hostName = "denshi";

      # Use stable version instead of latest like desktop
      # probably should not have it default? idk thats a later problem
      boot.kernelPackages = lib.mkFdesktoporce pkgs.linuxPackages;

      virtualisation = {
        podman.enable = lib.mkForce false;
        docker = {
          enable = true;
          enableOnBoot = true;
          autoPrune.enable = true;
        };
      };
      environment.systemPackages = [ pkgs.docker-compose ];

      zrawSwap.enable = true;
      services.smartd.enable = true;

      services.openssh.settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
      };

      users.users.flonc.openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKh6NzCQwbsTAkCSXplSc1eiMZHcKNv63QUfqGOyknkV flonc@nixos"
      ];
      users.users.root.openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKh6NzCQwbsTAkCSXplSc1eiMZHcKNv63QUfqGOyknkV flonc@nixos"
      ];

      sops.age.sshKeyPaths = lib.mkForce [ ];
      sops.gnupg.sshKeyPaths = lib.mkForce [ ];
      sops.age.keyFile = "/var/lib/sops-nix/key.txt";
    };
}
