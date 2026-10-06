{ ... }: {
  flake.nixosModules.fish = { ... }: {
    # Enable fish support at system level (adds to /etc/shells, completions, etc.)
    # The login shell itself is set per user, see modules/users/<name>/default.nix.
    programs.fish.enable = true;
  };

  flake.homeModules.fish = { pkgs, ... }: {
    programs.zoxide.enable = true; # adds `zoxide init fish` for interactive shells

    programs.fish = {
      enable = true;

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

      # direnv's fish hook comes from the NixOS `programs.direnv` module,
      # starship/zoxide hooks from their home-manager modules.
      # ssh-agent is provided by gcr-ssh-agent (enabled with gnome-keyring).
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
