{ inputs, ... }: {
  flake.nixosModules.vermillionConfiguration = { config, pkgs, ... }: {

    imports = [
      ./_hardware-configuration.nix
    ];

    # ── Hostname ──────────────────────────────────────────────────────────
    networking.hostName = "vermillion";

    # ── Kernel & Hardware ─────────────────────────────────────────────────
    boot.kernelPackages = pkgs.linuxPackages_latest;
    boot.kernelModules = [ "dell_smbios" "dcdbas" ];

    hardware.opentabletdriver.enable = true;
    hardware.opentabletdriver.daemon.enable = true;
    hardware.bluetooth.enable = true;

    # ── NVIDIA (PRIME offload) ────────────────────────────────────────────
    # Intel iGPU drives the display; the T600 is powered on on demand.
    # Run something on the dGPU with `nvidia-offload <cmd>`
    # (Steam launch options: `nvidia-offload %command%`).
    hardware.graphics.enable = true;
    services.xserver.videoDrivers = [ "nvidia" ]; # also applies on Wayland/niri

    hardware.nvidia = {
      open = true; # T600 is Turing, supported by the open kernel modules
      modesetting.enable = true;
      powerManagement.enable = true;
      powerManagement.finegrained = true; # power the dGPU off when idle
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;
      prime = {
        offload.enable = true;
        offload.enableOffloadCmd = true;
        intelBusId = "PCI:0:2:0";
        nvidiaBusId = "PCI:1:0:0";
      };
    };

    # environment.enableAllTerminfo = true;  # TODO: broken upstream (rxvt-unicode fails with GCC 16)

    # ── Power & Thermal ───────────────────────────────────────────────────
    services.thermald.enable = true;
    services.power-profiles-daemon.enable = true;
    # Governor is left to power-profiles-daemon (use `powerprofilesctl set performance`).
    services.upower.enable = true;

    # ── Networking & Services ─────────────────────────────────────────────
    services.tailscale.enable = true;
    services.printing.enable = true;

    # ── Display & Desktop ─────────────────────────────────────────────────
    services.libinput.enable = true;

    services.displayManager.noctalia-greeter.enable = true;

    programs.niri.enable = true;
    services.gnome.gnome-keyring.enable = true;
    security.pam.services.swaylock = { };

    programs.noctalia = {
      enable = true;
      # Use the flake input's (newer) build instead of the nixpkgs one.
      package = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default;
      systemd.enable = true;
    };

    # ── Screen blanking (user session) ────────────────────────────────────
    # swayidle as a systemd *user* service, started with the graphical
    # session.  niri does NOT implement wlr-output-power-management-v1, so
    # wlopm can't be used; drive DPMS through niri's IPC instead (needs
    # NIRI_SOCKET, which niri imports into the user manager).  niri also
    # powers monitors back on by itself on input; the resume is a fallback.
    systemd.user.services.swayidle-dpms = {
      description = "Idle DPMS screen-off";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      # Order after the session target so WAYLAND_DISPLAY has been imported
      # into the user manager before swayidle tries to connect.
      after = [ "graphical-session.target" ];
      unitConfig.ConditionEnvironment = "WAYLAND_DISPLAY";
      serviceConfig = {
        Type = "simple";
        Restart = "on-failure";
        RestartSec = 5;
        ExecStart = builtins.concatStringsSep " " [
          "${pkgs.swayidle}/bin/swayidle -w"
          "timeout 300 '${config.programs.niri.package}/bin/niri msg action power-off-monitors'"
          "resume '${config.programs.niri.package}/bin/niri msg action power-on-monitors'"
        ];
      };
    };

    programs.firefox.enable = true;
    programs.steam.enable = true;

    # ── Developer Tools ───────────────────────────────────────────────────
    # Database provided by nix-index-database (no need to run `nix-index`).
    programs.nix-index = {
      enable = true;
      enableFishIntegration = true;
    };
    programs.nix-index-database.comma.enable = true;

    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    virtualisation.podman = {
      enable = true;
      dockerCompat = true;
      dockerSocket.enable = true;
      defaultNetwork.settings = { dns_enabled = true; };
    };
    users.users.swinchen.extraGroups = [ "podman" ];

    # ── System Packages ───────────────────────────────────────────────────
    # (agenix comes from modules/common; podman from virtualisation.podman;
    # swayidle is referenced by store path in swayidle-dpms above.)
    environment.systemPackages = with pkgs; [
      sshuttle
      libsmbios
      lm_sensors
      stress-ng
      s-tui
      nil
      nixd
      nix-doc
      nixpkgs-fmt
      ripgrep
      pciutils
      swaylock
      xwayland-satellite # X11 support for niri (Steam, etc.)
      mako
      libinput # CLI used by libinput-gestures
      libinput-gestures
      wmctrl
      devenv
      podman-tui
      wl-clipboard-rs
      feh
      distrobox
      distrobox-tui
    ];

    # ── State Version ─────────────────────────────────────────────────────
    system.stateVersion = "25.05";
  };
}
