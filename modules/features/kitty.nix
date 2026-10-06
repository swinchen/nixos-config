{ ... }: {
  flake.homeModules.kitty = { ... }: {
    # Managed by home-manager so stylix can theme it.
    programs.kitty = {
      enable = true;
      # settings.scrollback_lines = 10000;
    };
  };
}
