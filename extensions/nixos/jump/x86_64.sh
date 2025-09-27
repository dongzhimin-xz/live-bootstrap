if ! grep -q "vmlinuz64" /boot/grub/grub.cfg; then
    echo "Updating GRUB configuration"

    cp /boot/grub/grub.cfg /boot/grub/grub.cfg.bak

    sed -i 's|/boot/vmlinuz|/boot/vmlinuz64|;s|Linux live-bootstrap|Linux live-bootstrap 64|' /boot/grub/grub.cfg

    cat /boot/grub/grub.cfg.bak >> /boot/grub/grub.cfg
    rm /boot/grub/grub.cfg.bak
else
    echo "64bit GRUB entry already exists"
fi

echo "Jumping to 64 bit kernel"
# The --force is needed in case the bootstrap doesn't run as PID 1 (e.g. during development)
kexec --force --reuse-cmdline /boot/vmlinuz64
