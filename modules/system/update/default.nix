{
  flake.nixosModules.update =
    {pkgs, self, inputs, ...}:
    let
      flakeUrl = "github:HuntedRaven7/Freyja.nix#Muramasa";
      configRev = if (self.rev or null) == null then "unknown" else self.rev;
      inputRevs = builtins.mapAttrs (_name: input: input.rev or null) inputs;
    in {
      environment.systemPackages = [pkgs.nixos-rebuild];

      environment.etc."freyja/revision".text = "${configRev}\n";

      environment.etc."freyja/inputs.json".text = builtins.toJSON inputRevs + "\n";

      systemd.services.freyja-update = {
        path = [pkgs.nix pkgs.nixos-rebuild];
        description = "Switch to the current Freyja.nix configuration";
        wantedBy = ["multi-user.target"];
        wants = ["network-online.target"];
        after = ["network-online.target"];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "nixos-rebuild switch --flake ${flakeUrl}";
        };
      };

      systemd.timers.freyja-update = {
        wantedBy = ["timers.target"];
        timerConfig = {
          OnCalendar = "*-*-* 03:00:00";
          Persistent = "true";
          RandomizedDelaySec = "1800";
        };
      };
    };
}
