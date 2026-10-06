{ ... }: {
  flake.nixosModules.fonts = { pkgs, ... }: {
    fonts.packages = with pkgs; [
      nerd-fonts.commit-mono
      nerd-fonts.dejavu-sans-mono
      nerd-fonts.fira-mono
      nerd-fonts.meslo-lg
      nerd-fonts.symbols-only
      dejavu_fonts
      ubuntu-classic
      ubuntu-sans
      ubuntu-sans-mono
    ];
  };
}
