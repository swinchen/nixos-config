{ self, inputs, ... }: {
  flake.nixosConfigurations.vermillion = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.vermillionConfiguration
      self.nixosModules.common
      self.nixosModules.swinchen-desktop

      inputs.nix-index-database.nixosModules.nix-index
    ];
  };
}
