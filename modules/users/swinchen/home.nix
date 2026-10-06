{ ... }: {
  flake.homeModules.swinchen-home = { pkgs, ... }: {
    stylix = {
      enable = true;
      fonts = {
        serif.name = "DejaVu Serif";
        sansSerif.name = "DejaVu Sans";
        monospace.name = "CommitMono Nerd Font";
        emoji.name = "CommitMono Nerd Font";
      };
      fonts.sizes.terminal = 12;
      base16Scheme = "${pkgs.base16-schemes}/share/themes/onedark.yaml";
      # rofi isn't used (noctalia provides the launcher); this target only
      # emits a deprecation warning.
      targets.rofi.enable = false;
    };

    home.stateVersion = "25.05";

    programs.home-manager.enable = true;
  };
}
