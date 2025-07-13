# Being on 32 bit allows the system to have 4GiB of RAM at most.
# Some compilation steps may take more than that.
# Here we create a swapfile to ensure that there are at least 512MiB of memory available per core.

physical_kb=$(cat /proc/meminfo | grep MemTotal | awk '{print $2}') # using free would have been more convenient, but that's not available
physical=$((physical_kb / 1024))                                    # Convert from KiB to MiB
cores=$(nproc)

wanted=$((cores * 512))
swap=$((wanted - physical))

if ((swap > 0)); then
    echo "Setting up ${swap}MiB swapfile..."
    dd if=/dev/zero of=/swapfile bs=1M count=${swap} status=progress
    chmod 600 /swapfile
    mkswap /swapfile
    swapon /swapfile
    if [ -f /etc/fstab ]; then
        echo "/swapfile none swap defaults 0 0" >>/etc/fstab
    fi
else
    echo "Sufficient RAM is available. Skipping swapfile setup."
fi
