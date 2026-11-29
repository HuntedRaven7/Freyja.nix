{ self, ... }:
{
  flake.nixosModules.developer = {
    imports = with self.nixosModules; [
      git
      lazygit
      nvim
    ];
  };
}
