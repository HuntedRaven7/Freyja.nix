{
  flake.nixosModules.nvim = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.neovim ];

    xdg.configFile."nvim/init.lua".text = ''
      vim.opt.number = true
      vim.opt.relativenumber = true
      vim.opt.termguicolors = true
      vim.opt.mouse = "a"
      vim.opt.expandtab = true
      vim.opt.shiftwidth = 2
      vim.opt.tabstop = 2
    '';
  };
}
