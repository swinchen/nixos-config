{ self, inputs, ... }: {
  # Everything every host gets.
  flake.nixosModules.common = { pkgs, ... }: {
    imports = [
      self.nixosModules.boot
      self.nixosModules.locale
      self.nixosModules.nix-settings
      self.nixosModules.fonts
      self.nixosModules.networking
      self.nixosModules.openssh
      self.nixosModules.no-sleep
      self.nixosModules.pipewire

      inputs.stylix.nixosModules.stylix
      inputs.agenix.nixosModules.default
      inputs.home-manager.nixosModules.home-manager
    ];

    # agenix CLI, for editing secrets/*.age on any host.
    environment.systemPackages = [
      inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    # Global home-manager settings (apply to every user).
    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
    # Move pre-existing unmanaged dotfiles aside instead of failing activation.
    home-manager.backupFileExtension = "hm-bak";
    # Stylix is only enabled per user (not at the NixOS level), so its HM
    # module isn't auto-imported and has to be added here.
    home-manager.sharedModules = [
      inputs.stylix.homeModules.stylix
      # Stylix's HM overlays conflict with useGlobalPkgs. This is what stylix
      # itself sets when auto-importing.
      { stylix.overlays.enable = false; }
    ];
  };
}
