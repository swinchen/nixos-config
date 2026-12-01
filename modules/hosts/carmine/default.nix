{ self, inputs, ... }: {
  flake.nixosConfigurations.carmine = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.carmineConfiguration
      self.nixosModules.common
      self.nixosModules.swinchen
      self.nixosModules.esp-udev
    ];
  };
}
