{ inputs, ... }:
{
  imports = [
    inputs.flake-file.flakeModules.dendritic
  ];

  systems = [
    "aarch64-darwin"
    "x86_64-linux"
  ];
}
