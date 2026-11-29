{ inputs, ... }:
{
  flake.nixosModules.quickshell = { pkgs, ... }: {
    environment.systemPackages = [
      inputs.quickshell.packages.${pkgs.system}.quickshell
    ];
  };
}
