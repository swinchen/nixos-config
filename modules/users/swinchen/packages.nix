{ ... }: {
  flake.homeModules.swinchen-packages = { pkgs, ... }: {
    home.packages = with pkgs; [
      fastfetch
      unzip
      fd
      bluetui
      bluetuith
      rustup
      librewolf
      rsync
      evince
      xournalpp
      pinta
      imagemagick
      heroic
      brave
      flameshot
      python3
      lapce
      # protonmail-bridge-gui  # TODO: broken upstream (breakpad build failure)
      thunderbird
      geary
      teams-for-linux
      godot
      pavucontrol
      tuios
    ];
  };
}
