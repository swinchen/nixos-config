{ self, inputs, ... }: {
  flake.nixosConfigurations.vermillion = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.vermillionConfiguration
      self.nixosModules.common
      self.nixosModules.pipewire
      self.nixosModules.swinchen-desktop
      self.nixosModules.esp-udev

      inputs.nix-index-database.nixosModules.nix-index
    ];
  };
}
