{ inputs, lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    lib.optionalAttrs (system == "x86_64-linux") {
      checks = {
        # Instantiate the Darwin system on Linux without trying to build it
        darwin-eval = pkgs.writeText "darwin-eval" inputs.self.darwinConfigurations.darwin.system.drvPath;

        # Build the standalone Home Manager profile natively
        flonc-home = inputs.self.homeConfigurations.flonc.config.home.activationPackage;
      };
    }
    // lib.optionalAttrs (system == "aarch64-darwin") {
      checks.darwin = inputs.self.darwinConfigurations.darwin.system;
    };
}
