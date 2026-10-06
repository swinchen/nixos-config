{ ... }: {
  flake.homeModules.wezterm = { ... }: {
    # Managed by home-manager so stylix can theme it.
    programs.wezterm = {
      enable = true;
      # extraConfig = '' return { font_size = 14.0 } '';
    };
  };
}
