cd /nix/var/nix/gcroots/package/toplevel

# Boot NixOS for the first time, using the old kernel to avoid missing drivers
# This NixOS should generate a proper hardware-configuration.nix to detect the hardware and rebuild itself
kexec --force --reuse-cmdline --append="$(cat kernel-params) init=$(readlink -f init)" --initrd=./initrd /boot/vmlinuz64
