{ ... }: {
  flake.nixosModules.nix-settings = { ... }: {
    nixpkgs.config.allowUnfree = true;

    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    # "root" is trusted by default; users add themselves in
    # modules/users/<name>/default.nix.

    # Deduplicate the store on a schedule rather than during every build.
    nix.optimise.automatic = true;
    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
  };
}
