{ ... }: {
  flake.homeModules.starship = { config, lib, ... }: {
    programs.starship = {
      enable = true;
      # HM's fish hook only runs in interactive shells, but fish-async-prompt
      # renders the prompt in a non-interactive `fish -c` subprocess, which
      # needs fish_prompt/fish_right_prompt defined too. So init in shellInit.
      enableFishIntegration = false;
      # settings = { directory.format = "[ $path ]($style)"; };
    };

    programs.fish.shellInit = ''
      if test "$TERM" != dumb
        ${lib.getExe config.programs.starship.package} init fish | source
      end
    '';
  };
}
