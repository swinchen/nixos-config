{ ... }: {
  flake.homeModules.swinchen-home = { ... }: {
    home.stateVersion = "25.05";

    programs.home-manager.enable = true;
  };
}
