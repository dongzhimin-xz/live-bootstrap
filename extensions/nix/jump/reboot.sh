echo "Rebooting system..."
if command -v reboot >/dev/null; then
    reboot
else
    kexec --force --reuse-cmdline /boot/vmlinuz
fi
