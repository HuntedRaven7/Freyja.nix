{ inputs, ... }:
{
  flake.nixosModules.mango = inputs.mangowm.nixosModules.mango;
}
