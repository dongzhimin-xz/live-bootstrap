# resize2fs needs a working /etc/mtab
if ! [ -d /proc/self ]; then
    mount -t proc proc /proc
fi

resize2fs "/dev/${DISK}"
