{ self, inputs, ... }: {
  flake.nixosModules.helix = { pkgs, ... }: {
    environment.systemPackages = [
      self.packages.${pkgs.stdenv.hostPlatform.system}.wrappedHelix
    ];

    environment.sessionVariables = {
      COLORTERM = "truecolor";
      EDITOR = "hx";
    };
  };

  perSystem = { pkgs, ... }: {
    packages.wrappedHelix = inputs.wrapper-modules.wrappers.helix.wrap {
      inherit pkgs;

      settings = {
        theme = "onedark";

        editor = {
          line-number = "relative";
          idle-timeout = 300;
          insert-final-newline = true;
          rulers = [ 120 ];

          bufferline = "always";
          cursor-shape = {
            insert = "bar";
            normal = "block";
            select = "underline";
          };

          indent-guides = {
            render = true;
            character = "⋮";
            skip-levels = 1;
          };

          file-picker.git-ignore = true;

          lsp.display-messages = true;
        };

        keys = {
          insert = {
            "C-x" = ":reset-diff-change";
          };

          normal = {
            "C-x" = ":reset-diff-change";

            space = {
              i = ":toggle lsp.display-inlay-hints";
              x = "@<C-s>maf<A-;>t(be";
              X = "@<C-s>maf<A-;>t(begr";
            };
          };
        };
      };

      # Language server configuration from dotfiles
      languages = {
        language-server.clangd = {
          args = [ "--header-insertion=never" ];
        };
      };
    };
  };
}
