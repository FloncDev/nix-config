{ inputs, lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    lib.optionalAttrs (system == "x86_64-linux") {
      checks = {
        # Instantiate the Darwin system on Linux without trying to build it
        # Discard the string context so building this check doesn't pull in the
        # Darwin derivation's inputs (some aren't cached and can't build on Linux)
        darwin-eval = pkgs.writeText "darwin-eval" (
          builtins.unsafeDiscardStringContext inputs.self.darwinConfigurations.darwin.system.drvPath
        );

        # Build the standalone Home Manager profile natively
        flonc-home = inputs.self.homeConfigurations.flonc.config.home.activationPackage;
      };
    }
    // lib.optionalAttrs (system == "aarch64-darwin") {
      checks.darwin = inputs.self.darwinConfigurations.darwin.system;
    };
}
