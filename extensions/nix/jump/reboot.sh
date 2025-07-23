echo "Rebooting system..."
if command -v reboot >/dev/null; then
    reboot
else
    echo u >/proc/sysrq-trigger
    sync
    echo b >/proc/sysrq-trigger
fi
