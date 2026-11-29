{
  flake.nixosModules.git = {
    programs.git.enable = true;

    programs.git.config = {
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      core.editor = "nvim";
    };
  };
}
