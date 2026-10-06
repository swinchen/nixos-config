{ ... }: {
  flake.homeModules.ghostty = { ... }: {
    # Managed by home-manager so stylix can theme it.
    programs.ghostty = {
      enable = true;
      # settings.font-size = 14;
    };
  };
}
