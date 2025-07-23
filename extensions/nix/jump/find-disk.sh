# Extract the disk name as detected by GRUB from the kernel command line
# This has to be a jump script, so that bootstrap.cfg is reloaded afterwards

DISK=$(cat /proc/cmdline | sed -E 's|.*root=/dev/([^ ]*).*|\1|')

echo "DISK=${DISK}" >>/steps/bootstrap.cfg

exec /init
