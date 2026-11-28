{ ... }:
{
  perSystem = { pkgs, ... }: {
    formatter = pkgs.nixfmt-tree;

    devShells.default =
      let
        system = pkgs.stdenvNoCC.targetPlatform.system;
      in
      pkgs.mkShell {
        buildInputs = with pkgs; [
          nil
          nixfmt
          nixd
        ];
      };
  };
}
