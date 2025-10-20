(import <nixpkgs/nixos> {
  system = "x86_64-linux";
  configuration = ./bootstrap-configuration.nix;
}).config.system.build.toplevel
