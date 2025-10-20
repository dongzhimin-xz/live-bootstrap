if ! [ -e /proc/self/exe ]; then
    mount -t proc proc /proc
fi

if ! [ -e /dev/pts/ptmx ];
    mount -t devtmpfs dev /dev || true
    then mkdir -p /dev/pts
    mount -t devpts pts /dev/pts
fi

if ! (mount | grep -q 'tmpfs on /tmp'); then
    mkdir -p /tmp
    mount -t tmpfs tmpfs /tmp
fi

if ! (mount | grep -q 'tmpfs on /dev/shm'); then
    mkdir -p /dev/shm
    # mount options were taken from a running NixOS installation
    mount -t tmpfs -o nosuid,nodev tmpfs /dev/shm
fi
