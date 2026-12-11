{ ... }:
{
  perSystem = { pkgs, ... }: {
    formatter = pkgs.nixfmt;

    devShells.default =
      let
        system = pkgs.stdenvNoCC.targetPlatform.system;
      in
      pkgs.mkShell {
        buildInputs = with pkgs; [
          nil
          nixfmt
          nixd
          deploy-rs
        ];
      };
  };
}
