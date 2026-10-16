{ ... }: {
  # Personal config/layout lives in modules/users/<name>/zellij.nix.
  flake.nixosModules.zellij = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.zellij ];
  };
}
