{ ... }: {
  # GnuPG agent with a terminal pinentry.
  # Hosts are often used over SSH, so passphrase prompts must appear in the
  # calling terminal, not as a dialog on a (possibly unattended) local
  # graphical session.
  flake.nixosModules.gnupg = { pkgs, ... }: {
    programs.gnupg.agent = {
      enable = true; # installs gnupg + gpg-agent systemd user service

      # Written to /etc/gnupg/gpg-agent.conf as `pinentry-program`.
      # curses always prompts on $GPG_TTY, regardless of WAYLAND_DISPLAY etc.
      pinentryPackage = pkgs.pinentry-curses;

      # enableSSHSupport is intentionally left off: ssh-agent is provided by
      # gcr-ssh-agent (gnome-keyring), see fish.nix.

      # Cache passphrases for a working day so e.g. neomutt's OAuth2 token
      # refreshes don't keep prompting (defaults: 600s / 7200s).
      settings = {
        default-cache-ttl = 28800; # 8h since last use
        max-cache-ttl = 28800; # 8h hard limit
      };
    };
  };

  # pinentry-curses needs to know which terminal to draw on. gpg forwards
  # GPG_TTY to the agent on every request, so each SSH session works.
  flake.homeModules.gnupg = { ... }: {
    programs.fish.interactiveShellInit = ''
      set -gx GPG_TTY (tty)
    '';
  };
}
