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
          # renovate: datasource=custom.flatpak-flathub depName=com.discordapp.Discord packageName=com.discordapp.Discord
          commit = "c3cda049393c597e0c6364999df62154cc3c9c1eef0eec99f17f286a28b9cdc0";
        }
        {
          appId = "com.github.tchx84.Flatseal";
          origin = "flathub";
          # renovate: datasource=custom.flatpak-flathub depName=com.github.tchx84.Flatseal packageName=com.github.tchx84.Flatseal
          commit = "ef9fe38e9cb96c170ea579fe1bbf8c76011255d4962d7fc4b3aa4e0a6063f8ae";
        }
        {
          appId = "io.github.kolunmi.Bazaar";
          origin = "flathub";
          # renovate: datasource=custom.flatpak-flathub depName=io.github.kolunmi.Bazaar packageName=io.github.kolunmi.Bazaar
          commit = "ed23800cbe353b840929a1228374b4f1c45a832cef35bb21d20a386e568cdd2f";
        }
        {
          appId = "it.mijorus.gearlever";
          origin = "flathub";
          # renovate: datasource=custom.flatpak-flathub depName=it.mijorus.gearlever packageName=it.mijorus.gearlever
          commit = "76f4b07aefffc823b3605f9ce11fb9bb9b8beb36e6082ad390408bc7ec778835";
        }
        {
          appId = "org.prismlauncher.PrismLauncher";
          origin = "flathub";
          # renovate: datasource=custom.flatpak-flathub depName=org.prismlauncher.PrismLauncher packageName=org.prismlauncher.PrismLauncher
          commit = "cccaf1e00e0e4826d615a206f71099fb8da104f5754247ccc69e094d92a37cf6";
        }
        {
          appId = "org.localsend.localsend_app";
          origin = "flathub";
          # renovate: datasource=custom.flatpak-flathub depName=org.localsend.localsend_app packageName=org.localsend.localsend_app
          commit = "a7a6bc3f9debbbfd90c2e8874a83a5606db10b53dffc187449b0684991e7740c";
        }
        {
          appId = "org.mozilla.thunderbird";
          origin = "flathub";
          # renovate: datasource=custom.flatpak-flathub depName=org.mozilla.thunderbird packageName=org.mozilla.thunderbird
          commit = "2275a84e84bcff027d882af5c8e51b3679b0bf8ece922cb422d13c5794a22261";
        }
        {
          appId = "io.podman_desktop.PodmanDesktop";
          origin = "flathub";
          # renovate: datasource=custom.flatpak-flathub depName=io.podman_desktop.PodmanDesktop packageName=io.podman_desktop.PodmanDesktop
          commit = "fcb2f1628c23c67985a006de686712e01dbb552c3c176026462925691bc3f990";
        }
        {
          appId = "md.obsidian.Obsidian";
          origin = "flathub";
          # renovate: datasource=custom.flatpak-flathub depName=md.obsidian.Obsidian packageName=md.obsidian.Obsidian
          commit = "90a423fc974ebdf0476eef58abfd6e580802c93db5383e301162ecff9dec2bea";
        }
        {
          appId = "com.anthropic.ClaudeDesktop";
          origin = "flatpark";
          # renovate: datasource=custom.flatpak-flatpark depName=com.anthropic.ClaudeDesktop packageName=com.anthropic.ClaudeDesktop
          commit = "6646186c7f71926b31c7c8afee01858bcc4e73b451e191379202725d77431e4d";
        }
        {
          appId = "ai.unsloth.studio";
          origin = "flatpark";
          # renovate: datasource=custom.flatpak-flatpark depName=ai.unsloth.studio packageName=ai.unsloth.studio
          commit = "77abe8a918d0f56d8fd5f76c3b2a57071836cda6b251aec0973bfb4054ff9d1d";
        }
        {
          appId = "ai.storyteller.photocraft";
          origin = "flatpark";
          # renovate: datasource=custom.flatpak-flatpark depName=ai.storyteller.photocraft packageName=ai.storyteller.photocraft
          commit = "f85063dfc953d67938719374c9124ca9dba3b52b080495c73f3df230360c6cce";
        }
        {
          appId = "ai.storyteller.wordcraft";
          origin = "flatpark";
          # renovate: datasource=custom.flatpak-flatpark depName=ai.storyteller.wordcraft packageName=ai.storyteller.wordcraft
          commit = "63d94888e9ee29e5c5acb95b085cc332d61f55899616540fd286a850da6fbcba";
        }
        {
          appId = "ai.storyteller.gridcraft";
          origin = "flatpark";
          # renovate: datasource=custom.flatpak-flatpark depName=ai.storyteller.gridcraft packageName=ai.storyteller.gridcraft
          commit = "867ba9ea0a778a37ad6d0f55313d037e93b38fb97aefa96868f9be317bd82312";
        }
        {
          appId = "ai.storyteller.vectorcraft";
          origin = "flatpark";
          # renovate: datasource=custom.flatpak-flatpark depName=ai.storyteller.vectorcraft packageName=ai.storyteller.vectorcraft
          commit = "21d4a60c4afac9da01306a9e402edb1613a66173b3efd2ee9f0d82bdb10fccb6";
        }
        {
          appId = "ai.storyteller.craft-anything";
          origin = "flatpark";
          # renovate: datasource=custom.flatpak-flatpark depName=ai.storyteller.craft-anything packageName=ai.storyteller.craft-anything
          commit = "e566cca83569015fdfddbe257fc460a0ee744387e2229d4fbdc4313a0d42c147";
        }
        {
          appId = "com.openai.ChatGPT";
          origin = "flatpark";
          # renovate: datasource=custom.flatpak-flatpark depName=com.openai.ChatGPT packageName=com.openai.ChatGPT
          commit = "91f7551e8b7a26067968cc4d49ef604239791dbb69724a8c701464b29d90410c";
        }
      ];
    };
  };
}
