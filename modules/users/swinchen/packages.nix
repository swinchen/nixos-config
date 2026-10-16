{ ... }: {
  # Terminal / CLI tools: installed wherever swinchen exists.
  flake.homeModules.swinchen-packages = { pkgs, ... }: {
    home.packages = with pkgs; [
      fastfetch
      unzip
      fd
      bluetui
      bluetuith
      rustup
      rsync
      imagemagick
      python3
      tuios
    ];
  };

  # Graphical apps: only on hosts importing nixosModules.swinchen-desktop.
  flake.homeModules.swinchen-desktop-packages = { pkgs, ... }: {
    home.packages = with pkgs; [
      librewolf
      evince
      xournalpp
      pinta
      heroic
      brave
      flameshot
      lapce
      # protonmail-bridge-gui  # TODO: broken upstream (breakpad build failure)
      thunderbird
      geary
      teams-for-linux
      godot
      pavucontrol
    ];
  };
}
