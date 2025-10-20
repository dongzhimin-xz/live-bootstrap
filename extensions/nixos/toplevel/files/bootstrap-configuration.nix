# This is a really generic default configuration, that's used primarily to make sure
# that all needed distfiles are detected and downloaded.
# Therefore it should cover what nixos-generate-config produces
{ pkgs, lib, ... }: {
  imports = [ ./configuration.nix ];

  # The final config is build in a booted NixOS,
  # because that way, we can detect the disks by UUID

  boot.postBootCommands = ''
    set -eux

    export PATH="${lib.makeBinPath [
      pkgs.coreutils
      pkgs.gnugrep
      pkgs.gnused
      pkgs.nixos-install-tools
      pkgs.nixos-rebuild
    ]}"

    export NIX_PATH=nixpkgs=/nix/var/nix/profiles/per-user/root/channels/nixpkgs:nixos-config=/etc/nixos/configuration.nix

    # Generate a fresh configuration for the system we're running on
    nixos-generate-config

    . /steps/bootstrap.cfg

    # Get disk to install GRUB to
    PHYSICAL=''${DISK}

    # take care of e.g. "sda1"
    if echo "''${DISK}" | grep -Eq '^[a-z]{3}[0-9]+$'
    then
        PHYSICAL=$(echo "''${DISK}" | sed -E 's/^([a-z]{3})[0-9]+$/\1/')
    fi

    # take care of e.g. "mmcblk0p1"
    if echo "''${DISK}" | grep -Eq '^[a-z0-9]{3,}p[0-9]+$'
    then
        PHYSICAL=$(echo "''${DISK}" | sed -E 's/^([a-z0-9]{3,})p[0-9]+$/\1/')
    fi

    # Modify configuration.nix to set the correct GRUB device
    sed -i "s|\"nodev\"|\"/dev/''${PHYSICAL}\"|" /etc/nixos/configuration.nix

    # Set the swapfile size
    sed -i -E 's|(size *= *)null( *;)|\1'"''${SWAP_SIZE}"'\2|' /etc/nixos/configuration.nix

    # Copy over kernel args
    cmdline=""
    for arg in $(cat /proc/cmdline); do
      if [[ "$arg" =~ BOOT_IMAGE.* ]] \
      || [[ "$arg" =~ root=.* ]] \
      || [[ "$arg" =~ init=.* ]] \
      || [[ "$arg" =~ kexec_jump_back_entry=.* ]] \
      || [[ "$arg" == rootwait ]] \
      || [[ "$arg" == rw ]] \
      || [[ "$arg" == ro ]]
      then
        echo Skipping "$arg"
        continue
      fi
      cmdline="$cmdline \"$arg\""
    done
    cmdline="$cmdline "
    sed -i -E 's|(boot.kernelParams *= *\[) *(\];)|\1'"$cmdline"'\2|' /etc/nixos/configuration.nix

    nixos-rebuild boot --install-bootloader --log-format bar-with-logs

    # Reboot
    # If this is running integrated into the bootstrap chain, this is where the bootstrap will end,
    # because QEMU runs with -no-reboot
    sync
    echo b > /proc/sysrq-trigger
  '';
}
