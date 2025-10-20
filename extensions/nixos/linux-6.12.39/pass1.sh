. "$SRCDIR/nix-build-helper.sh"

src_install () {
    default

    # Install the kernel to /boot
    install -Dm644 result/bzImage "${DESTDIR}/boot/vmlinuz64"
}
