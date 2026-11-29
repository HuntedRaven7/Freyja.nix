let
  flakeUrl = "github:HuntedRaven7/Freyja.nix#Muramasa";
in
{
  flake.nixosModules.update = { pkgs, ... }: {
    systemd.services.freyja-update = {
      description = "Switch to the current Freyja.nix configuration";
      wantedBy = [ "multi-user.target" ];
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.nixos-rebuild}/bin/nixos-rebuild switch --flake ${flakeUrl}";
      };
    };

    systemd.timers.freyja-update = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "*-*-* 03:00:00";
        Persistent = "true";
        RandomizedDelaySec = "1800";
      };
    };
  };
}
