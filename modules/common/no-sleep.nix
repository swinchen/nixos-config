{ ... }: {
  flake.nixosModules.no-sleep = { ... }: {
    systemd.sleep.settings = {
      Sleep = {
        AllowSuspend = "no";
        AllowHibernation = "no";
        AllowHybridSleep = "no";
        AllowSuspendThenHibernate = "no";
      };
    };

    # Kernel-level console blanking (TTY / framebuffer fallback, 5 min)
    boot.kernelParams = [ "consoleblank=300" ];
  };
}
