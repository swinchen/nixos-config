{ ... }: {
  flake.nixosModules.fish = { ... }: {
    # Enable fish support at system level (adds to /etc/shells, completions, etc.)
    # The login shell itself is set per user, see modules/users/<name>/default.nix.
    programs.fish.enable = true;
  };

  # Neutral home-manager side: lets other modules (starship, gnupg, ...) hook
  # into fish. Plugins, functions and other preferences belong in the user's
  # own module (e.g. modules/users/swinchen/fish.nix).
  flake.homeModules.fish = { ... }: {
    programs.fish.enable = true;
  };
}
