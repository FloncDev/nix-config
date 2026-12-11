{ inputs, ... }:
let
  # use deploy-rs binary from nixpkgs
  deployLib =
    system:
    let
      pkgs = inputs.nixpkgs.legacyPackages.${system};
      deployPkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [
          inputs.deploy-rs.overlays.default
          (final: prev: {
            deploy-rs = {
              inherit (pkgs) deploy-rs;
              lib = prev.deploy-rs.lib;
            };
          })
        ];
      };
    in
    deployPkgs.deploy-rs.lib;

  nixosNode = system: hostname: name: {
    inherit hostname;
    sshUser = "root";
    user = "root";
    profiles.system.path = (deployLib system).activate.nixos inputs.self.nixosConfigurations.${name};
  };
in
{
  flake-file.inputs.deploy-rs = {
    url = "github:serokell/deploy-rs";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # `deploy .#pi` / `deploy .#denshi`, or `deploy .` for every node.
  # Builds happen on the machine running deploy; magic rollback reverts the
  # target automatically if SSH can't reconnect after activation.
  flake.deploy.nodes = {
    # Tailscale MagicDNS names. Override with e.g. `--hostname 192.168.0.5`.
    pi = nixosNode "aarch64-linux" "pi" "pi";
    denshi = nixosNode "x86_64-linux" "denshi" "denshi";
  };
}
