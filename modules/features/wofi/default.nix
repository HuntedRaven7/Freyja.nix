{
  flake.nixosModules.wofi = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.wofi ];
  };
}
