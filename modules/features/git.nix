{ ... }: {
  # Git is configured through home-manager rather than a wrapper.
  # The config goes to ~/.config/git/config, which every git binary reads
  # (including a devenv/nix-shell git, libgit2, gitoxide, IDEs, etc.).
  #
  # Only neutral defaults live here. Identity, aliases and other personal
  # preferences belong in the user's own module (e.g. modules/users/swinchen/git.nix).
  flake.homeModules.git = { lib, ... }: {
    programs.git = {
      enable = true;

      settings = {
        push = {
          default = lib.mkDefault "simple";
          autoSetupRemote = lib.mkDefault true;
        };

        merge.conflictstyle = lib.mkDefault "zdiff3";
        tag.sort = lib.mkDefault "version:refname";
        color.ui = lib.mkDefault "auto";
        init.defaultBranch = lib.mkDefault "main";
        rerere.enabled = lib.mkDefault true;
      };
    };
  };
}
