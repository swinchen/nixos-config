{ self, ... }: {
  # Graphical additions for swinchen: terminals, GUI apps and stylix theming.
  # Import this instead of `self.nixosModules.swinchen` on hosts with a desktop.
  flake.nixosModules.swinchen-desktop = { ... }: {
    imports = [ self.nixosModules.swinchen ];

    home-manager.users.swinchen.imports = with self.homeModules; [
      alacritty
      kitty
      ghostty
      wezterm

      swinchen-stylix
      swinchen-desktop-packages
    ];
  };

  flake.homeModules.swinchen-stylix = { pkgs, ... }: {
    stylix = {
      enable = true;
      fonts = {
        serif.name = "DejaVu Serif";
        sansSerif.name = "DejaVu Sans";
        monospace.name = "CommitMono Nerd Font";
        emoji.name = "CommitMono Nerd Font";
      };
      fonts.sizes.terminal = 12;
      # Without a cursor theme niri falls back to a missing "default" theme.
      cursor = {
        package = pkgs.bibata-cursors;
        name = "Bibata-Modern-Classic";
        size = 24;
      };
      base16Scheme = "${pkgs.base16-schemes}/share/themes/onedark.yaml";
      # rofi isn't used (noctalia provides the launcher); this target only
      # emits a deprecation warning.
      targets.rofi.enable = false;
    };
  };
}
