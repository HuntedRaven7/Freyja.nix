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
          appId = "com.github.tchx84.Flatseal";
          origin = "flathub";
        }
        {
          appId = "io.github.kolunmi.Bazaar";
          origin = "flathub";
        }
        {
          appId = "it.mijorus.gearlever";
          origin = "flathub";
        }
        {
          appId = "org.prismlauncher.PrismLauncher";
          origin = "flathub";
        }
        {
          appId = "org.localsend.localsend_app";
          origin = "flathub";
        }
        {
          appId = "org.mozilla.thunderbird";
          origin = "flathub";
        }
        {
          appId = "io.podman_desktop.PodmanDesktop";
          origin = "flathub";
        }
        {
          appId = "md.obsidian.Obsidian";
          origin = "flathub";
        }
        {
          appId = "com.anthropic.ClaudeDesktop";
          origin = "flatpark";
        }
        {
          appId = "ai.unsloth.studio";
          origin = "flatpark";
        }
        {
          appId = "ai.storyteller.photocraft";
          origin = "flatpark";
        }
        {
          appId = "ai.storyteller.wordcraft";
          origin = "flatpark";
        }
        {
          appId = "ai.storyteller.gridcraft";
          origin = "flatpark";
        }
        {
          appId = "ai.storyteller.vectorcraft";
          origin = "flatpark";
        }
        {
          appId = "ai.storyteller.craft-anything";
          origin = "flatpark";
        }
        {
          appId = "com.openai.ChatGPT";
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
