{
  inputs,
  lib,
  ...
}: {
  flake.nixosModules.flatpak = {
    imports = [inputs.nix-flatpak.nixosModules.nix-flatpak];

    services.flatpak = {
      enable = true;
      # mkOptionDefault keeps nix-flatpak's default Flathub remote alongside FlatPark.
      remotes = lib.mkOptionDefault [
        {
          name = "flatpark";
          location = "https://dl.flatpark.org/flatpark.flatpakrepo";
        }
      ];
      packages = [
        {
          appId = "com.discordapp.Discord";
          origin = "flathub";
        }
        {
          appId = "com.spotify.Client";
          origin = "flathub";
        }
        {
          appId = "org.signal.Signal";
          origin = "flathub";
        }
        {
          appId = "org.videolan.VLC";
          origin = "flathub";
        }
        {
          appId = "com.ollama.Ollama";
          origin = "flatpark";
        }
        {
          appId = "dev.commandline.waveterm";
          origin = "flatpark";
        }
        {
          appId = "com.genymobile.scrcpy";
          origin = "flatpark";
        }
      ];
      update.auto = {
        enable = true;
        onCalendar = "weekly";
      };
    };
  };
}
