{
  flake.nixosModules.gaming = {
    inputs,
    self,
    ...
  }: {
    imports = with self.nixosModules; [
      steam
      gamescope
      gamingTools
      streamController
      (inputs.aagl.nixosModules.default)
    ];

    hardware.steam-hardware.enable = true;

    nix.settings = {
      substituters = [
        "https://ezkea.cachix.org"
      ];
      trusted-public-keys = [
        "ezkea.cachix.org-1:ioBmUbJTZIKsHmWWXPe1FSFbeVe+afhfgqgTSNd34eI="
      ];
    };

    programs.anime-game-launcher.enable = true;
    programs.honkers-railway-launcher.enable = true;
    programs.sleepy-launcher.enable = true;
  };
}
