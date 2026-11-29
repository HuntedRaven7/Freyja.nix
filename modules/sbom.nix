{
  self,
  inputs,
  ...
}: {
  flake.sboms = inputs.nix-sbom-helper.sbomsForFlakeOutputs self;
}
