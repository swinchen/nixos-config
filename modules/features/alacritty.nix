{ ... }: {
  flake.homeModules.alacritty = { ... }: {
    # Managed by home-manager so stylix can theme it (colors + fonts come
    # from stylix; see stylix.fonts in modules/users/swinchen/home.nix).
    programs.alacritty = {
      enable = true;
      settings = {
        env.TERM = "xterm-256color";
        terminal.shell = "fish";
        selection.save_to_clipboard = true;
        scrolling.history = 10000;
      };
    };
  };
}
