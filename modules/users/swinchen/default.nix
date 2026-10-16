{ self, ... }: {
  # Everything about the swinchen user lives in this directory.
  #
  # Hosts opt in by importing one of:
  #   self.nixosModules.swinchen          account + CLI environment (any host)
  #   self.nixosModules.swinchen-desktop  the above + terminals, GUI apps, stylix
  #                                       (see ./desktop.nix)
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
      # Host-specific groups (e.g. "podman") are added in the host's config;
      # these lists merge.
      extraGroups = [
        "networkmanager"
        "wheel"
        "input"
        "dialout"
      ];
    };

    # These lists merge with the ones in modules/common.
    services.openssh.settings.AllowUsers = [ "swinchen" ];
    # Lets devenv (and other flakes) use their extra binary caches.
    # Note: trusted users can effectively act as root over the Nix store.
    nix.settings.trusted-users = [ "swinchen" ];

    home-manager.users.swinchen = {
      imports = with self.homeModules; [
        # Shared features
        starship
        fish
        git
        gnupg

        # swinchen's own preferences
        swinchen-home
        swinchen-fish
        swinchen-git
        swinchen-zellij
        swinchen-packages
      ];

      home.username = "swinchen";
      home.homeDirectory = "/home/swinchen";
    };
  };
}
