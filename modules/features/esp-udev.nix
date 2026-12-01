{ ... }: {
  flake.nixosModules.esp-udev = { ... }: {
    services.udev.extraRules = ''
      # Espressif Native USB (JTAG/Serial & DFU)
      SUBSYSTEMS=="usb", ATTRS{idVendor}=="303a", MODE="0666", TAG+="uaccess"
      # Silicon Labs CP210x
      SUBSYSTEMS=="usb", ATTRS{idVendor}=="10c4", MODE="0666", TAG+="uaccess"
      # QinHeng CH340/CH341
      SUBSYSTEMS=="usb", ATTRS{idVendor}=="1a86", MODE="0666", TAG+="uaccess"
      # FTDI
      SUBSYSTEMS=="usb", ATTRS{idVendor}=="0403", MODE="0666", TAG+="uaccess"
    '';
  };
}
