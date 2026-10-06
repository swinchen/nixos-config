{ self, ... }: {
  # Everything about the swinchen user lives in this directory.
  # Hosts opt in by importing `self.nixosModules.swinchen`.
  flake.nixosModules.swinchen = { pkgs, ... }: {
    # System-level halves of features this user needs.
    imports = with self.nixosModules; [
      helix
      fish
      gnupg
      zellij
    ];

    users.users.swinchen = {
      isNormalUser = true;
      description = "swinchen";
      shell = pkgs.fish;
      extraGroups = [
        "networkmanager"
        "wheel"
        "input"
        "dialout"
        "plugdev"
        "podman"
      ];
    };

    # These lists merge with the ones in modules/common.
    services.openssh.settings.AllowUsers = [ "swinchen" ];
    # Lets devenv (and other flakes) use their extra binary caches.
    nix.settings.trusted-users = [ "swinchen" ];

    home-manager.users.swinchen = {
      imports = with self.homeModules; [
        starship
        fish
        git
        gnupg
        alacritty
        zellij
        kitty
        ghostty
        wezterm

        swinchen-home
        swinchen-packages
      ];

      home.username = "swinchen";
      home.homeDirectory = "/home/swinchen";
    };
  };
}
