echo "Restarting kernel..."
kernel=/boot/vmlinuz
if [ -f /boot/vmlinuz64 ]; then
    kernel=/boot/vmlinuz64
fi

cmdline=$(cat /proc/cmdline)
if ! (echo "$cmdline" | grep -q 'root='); then
    # Append the root= kernel parameter if it is not set yet, to make sure that
    # the kernel will find the root disk
    cmdline="${cmdline} root=/dev/${DISK}"
fi
# Make the root partition read-write
cmdline="$(echo "$cmdline" | sed -E 's/(^| )ro( |$)//') rw"

echo "kexec> ${kernel} ${cmdline}"
kexec --force --command-line="${cmdline}" "${kernel}"
