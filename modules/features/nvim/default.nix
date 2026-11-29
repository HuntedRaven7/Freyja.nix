{
  flake.nixosModules.nvim = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.neovim ];
  };
}
