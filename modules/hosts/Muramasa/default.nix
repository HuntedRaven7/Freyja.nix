{
  self,
  inputs,
  ...
}: {
  flake.nixosConfigurations.Muramasa = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit self inputs; };
    modules = with self.nixosModules; [
      core
      user
      drivers
      workstation
      update
      ../../../hosts/Muramasa/hardware-configuration.nix
    ];
  };
}
