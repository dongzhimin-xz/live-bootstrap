echo "Updating GRUB configuration"
sed -i 's|/boot/vmlinuz|/boot/vmlinuz64|' /boot/grub/grub.cfg

echo "Jumping to 64 bit kernel"
# The --force is needed in case the bootstrap doesn't run as PID 1 (e.g. during development)
kexec --force --reuse-cmdline /boot/vmlinuz64
