{ inputs, ... }:
{
  flake.nixosConfigurations = inputs.self.lib.mkNixos "x86_64-linux" " desktop";

  flake.modules.nixos.desktop =
    { pkgs, lib, ... }:
    {
      imports = [ ];
    };
}
