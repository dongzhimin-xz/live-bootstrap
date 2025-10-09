# Extract the disk name as detected by GRUB from the kernel command line
# This has to be a jump script, so that bootstrap.cfg is reloaded afterwards

# If the root= parameter is not present, the system wasn't rebooted after the initial bootstrap
# We'll assume that the DISK variable is still correct
if cat /proc/cmdline | grep -q 'root='; then
    DISK=$(cat /proc/cmdline | sed -E 's|.*root=/dev/([^ ]*).*|\1|')

    echo "DISK=${DISK}" >>/steps/bootstrap.cfg
fi

exec /init
