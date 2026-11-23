{ ... }: {
  # swinchen's personal fish setup, layered on top of features/fish.nix.
  flake.homeModules.swinchen-fish = { pkgs, ... }: {
    programs.zoxide.enable = true; # adds `zoxide init fish` for interactive shells

    programs.fish = {
      plugins = [
        {
          name = "fish-async-prompt";
          src = pkgs.fetchFromGitHub {
            owner = "acomagu";
            repo = "fish-async-prompt";
            rev = "316aa03c875b58e7c7f7d3bc9a78175aa47dbaa8";
            sha256 = "J7y3BjqwuEH4zDQe4cWylLn+Vn2Q5pv0XwOSPwhw/Z0=";
          };
        }
      ];

      # Other fish hooks come from elsewhere: direnv from the NixOS
      # `programs.direnv` module (where enabled), zoxide from its home-manager
      # module, starship from features/starship.nix, GPG_TTY from
      # features/gnupg.nix.
      interactiveShellInit = ''
        set fish_greeting
        set fish_prompt_pwd_dir_length 0
      '';

      shellInit = ''
        fish_add_path -pP "$HOME/.cargo/bin"
      '';

      functions = {
        fish_mode_prompt = "";

        # Remove line N from ~/.ssh/known_hosts (or use `ssh-keygen -R <host>`).
        rmkh = {
          description = "Delete line N from ~/.ssh/known_hosts";
          body = ''sed -i "$argv[1]d" "$HOME/.ssh/known_hosts"'';
        };

        git-review = {
          description = "Review branch changes in helix, allowing to use motion keys/search";
          argumentNames = [ "branch" "base" ];
          body = ''
            set -q base[1]; or set base main

            # Refuse to run with uncommitted changes to tracked files
            git update-index -q --refresh
            if not git diff-index --quiet HEAD --
                echo "review: uncommitted changes; commit or stash first" >&2
                return 1
            end

            set mb (git merge-base $base $branch); or return
            set files (git diff --name-only --diff-filter=d $mb $branch); or return

            git switch --detach $branch; or return
            git reset -q $mb
            hx $files

            git reset -q --hard $branch
            git switch -
          '';
        };

        git-clean-branches = {
          description = "Delete all fully merged local and remote branches";
          body = ''
            set -l DRY_RUN
            for option in $argv
                switch "$option"
                    case -d --dry-run
                        set DRY_RUN true
                    case \*
                        printf "Error: unknown option %s\n" $option
                        return 1
                end
            end

            set -l DEFAULT (git getdefault)
            or return 1

            git checkout $DEFAULT &>/dev/null
            git fetch
            git remote prune origin

            set -l MERGED_LOCAL (git branch --merged origin/$DEFAULT | string replace -r '^[*+ ] ' "" | string match -v -- $DEFAULT)
            if test -n "$MERGED_LOCAL"
                echo
                echo "The following local branches are fully merged and will be removed:"
                echo $MERGED_LOCAL
                read --local --prompt-str "Continue (y/N)? " REPLY
                if test "$REPLY" = "y"
                    for branch in $MERGED_LOCAL
                        if test $DRY_RUN
                            echo "Would delete local branch: '$branch'"
                        else
                            echo "Deleting local branch: '$branch'"
                            git branch --quiet --delete $branch
                        end
                    end
                end
            end

            set -l MERGED_ON_REMOTE (git branch -r --merged origin/$DEFAULT | string trim | string match -v -- 'origin/HEAD *' | string replace -r '^origin/' "" | string match -v -- $DEFAULT)
            if test -n "$MERGED_ON_REMOTE"
                echo
                echo "The following remote branches are fully merged and will be removed:"
                echo $MERGED_ON_REMOTE
                read --local --prompt-str "Continue (y/N)? " REPLY
                if test "$REPLY" = "y"
                    for branch in $MERGED_ON_REMOTE
                        if test $DRY_RUN
                            echo "Would delete remote branch: '$branch'"
                        else
                            echo "Deleting remote branch: '$branch'"
                            git push --quiet origin :$branch
                        end
                    end
                end
            end

            echo "Done!"
          '';
        };
      };
    };
  };
}
