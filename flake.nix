{

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
    nix-basement.url = "github:nix-prefab/nix-basement/flake-part-stories";
  };

  outputs = inputs@{ nix-basement , ... }:
  nix-basement.lib.constructFlake { inherit inputs; root = ./.; }
  ({ lib, ... }: {
    systems = [ "x86_64-linux" ];

    perSystem = { pkgs, ... }: {
      shell.packages = with pkgs; [
        (python3.withPackages (py: with py; [
          requests
        ]))

        e2fsprogs
        qemu_kvm
        parted
      ];
    };
  });

}
