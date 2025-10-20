{ lib, ... }: {
  imports = [ ./hardware-configuration.nix ];

  boot.loader.grub = {
    enable = true;
    device = "nodev";
    splashImage = null; # Keep GRUB in text mode
    gfxmodeBios = "keep";
    gfxpayloadBios = "keep";
    extraConfig = ''
      serial --speed=115200 --unit=0
      terminal_input console serial
      terminal_output console serial
    '';
  };

  # This will be filled in by the first boot script
  boot.kernelParams = [ ];

  # Re-create the swapfile in NixOS
  swapDevices = [
    {
      device = "/swapfile";
      size = null; # Will be filled in by the first boot script
    }
  ];

  # Prevent accidentally overriding nixpkgs with the unmodified upstream version
  system.defaultChannel = "https://git.cs.tu-dortmund.de/nico.jansen/nixpkgs/archive/bootstrap.zip";

  # Explicitly disable the binary cache
  nix.settings = {
    substituters = lib.mkForce [ ];
    trusted-public-keys = lib.mkForce [ ];
  };

  # This way we don't have to set a root password
  services.getty.autologinUser = "root";

  system.stateVersion = "25.05";
}
