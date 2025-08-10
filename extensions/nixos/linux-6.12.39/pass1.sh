src_get () {
    :
}

src_unpack () {
    mkdir -p ${pkg}
}

src_compile () {
    # Set the tempdir to something not on tmpfs so that we don't run out of space during the build
    mkdir -p /nix/build
    TMPDIR=/nix/build nix-build --log-format bar-with-logs ./linux.nix
}

src_install () {
    install -Dm644 result/bzImage "${DESTDIR}/boot/vmlinuz64"
}
