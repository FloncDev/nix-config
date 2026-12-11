{ inputs, ... }:
{
  flake.darwinConfigurations = inputs.self.lib.mkDarwin "aarch64-darwin" "darwin";

  flake.modules.darwin.darwin = {
    imports = with inputs.self.modules.darwin; [
      default
      flonc
      default-apps
    ];

    homebrew = {
	enable = true;
	brews = [
	    "qt"
	];
    };

    networking.hostName = "darwin";
  };
}
