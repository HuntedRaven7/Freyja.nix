{
  flake.nixosModules.lima = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.lima ];
  };
}
