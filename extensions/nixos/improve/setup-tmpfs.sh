tmpfs_gib=32
tmpfs_inodes=4M # per default, the live-bootstrap kernel only allocates 100K inodes, which makes some builds fail (e.g. gitMinimal). 4M is what bare-metal NixOS uses.
swapfile=/nix-build-swap

# Create a swapfile of the same size to ensure that the tmpfs doesn't make us run OOM
if ! (swapon -s | grep -q $swapfile); then
    if ! [ -f $swapfile ]; then
        echo "Creating ${tmpfs_gib}GiB swapfile at $swapfile to hold build data"
        dd if=/dev/zero of=$swapfile bs=1M count=${tmpfs_gib}K
        chmod 600 $swapfile
        mkswap $swapfile
    fi
    swapon $swapfile
fi

mount -o remount,size=${tmpfs_gib}G,nr_inodes=${tmpfs_inodes} /tmp
echo "Remounted /tmp with size ${tmpfs_gib}GiB and ${tmpfs_inodes} inodes"
