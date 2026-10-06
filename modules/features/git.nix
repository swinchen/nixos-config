{ ... }: {
  # Git is configured through home-manager rather than a wrapper.
  # The config goes to ~/.config/git/config, which every git binary reads
  # (including a devenv/nix-shell git, libgit2, gitoxide, IDEs, etc.).
  flake.homeModules.git = { ... }: {
    programs.git = {
      enable = true;

      # Private / machine-local overrides (e.g. work identity, sendemail creds).
      includes = [
        { path = "~/.gitprivate"; }
        { path = "~/themes.gitconfig"; }
      ];

      settings = {
        user = {
          name = "Sam Winchenbach";
          email = "sam.winchenbach@analog.com";
        };

        diff.renameLimit = 10000;

        push = {
          default = "simple";
          autoSetupRemote = true;
        };

        core = {
          editor = "hx";
          excludesFile = "~/.gitignore";
        };

        merge = {
          renamelimit = 10000;
          ff = "only";
          conflictstyle = "zdiff3";
        };

        rebase.instructionFormat = "(%an) %s";
        tag.sort = "version:refname";
        color.ui = "auto";
        submodule.recurse = true;
        init.defaultBranch = "main";
        rerere.enabled = true;

        sendemail = {
          smtpencryption = "tls";
          smtpserverport = 587;
        };

        format.signOff = "yes";

        pretty.fixes = ''Fixes: %h ("%s")'';

        alias = {
          adog = "log --all --decorate --oneline --graph";
          getdefault = "!git symbolic-ref refs/remotes/origin/HEAD | sed 's@^refs/remotes/origin/@@'";
          closeout = ''!f() { DEFAULT=$(git getdefault); CURRENT=$(git rev-parse --abbrev-ref HEAD); DEL=''${1:-''${CURRENT}}; FETCH=''${2:-1}; if [ "''${FETCH}" = "1" ]; then printf 'Fetching...\n'; git fetch -Ppat; fi; if [ "''${DEL}" = "''${CURRENT}" ]; then git checkout ''${DEFAULT}; git rebase; fi; git branch -d ''${DEL}; }; f'';
          closegone = "!git gone | xargs -I '{}' -r -n1 git closeout '{}' 0";
          gone = "! git fetch -p && git for-each-ref --format '%(refname:short) %(upstream:track)' | awk '$2 == \"[gone]\" {print $1}'";
        };
      };
    };

    # Sets core.pager / interactive.diffFilter to the store path of delta.
    # programs.delta = {
    #   enable = true;
    #   enableGitIntegration = true;
    #   options = {
    #     navigate = true;
    #     dark = true;
    #     features = "chameleon";
    #   };
    # };
  };
}
