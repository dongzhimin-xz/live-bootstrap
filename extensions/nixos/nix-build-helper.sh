default_src_get () {
    :
}

default_src_unpack () {
    mkdir -p ${pkg}
}

default_src_configure () {
    :
}

default_src_compile () {
    # Set the tempdir to something not on tmpfs so that we don't run out of space during the build
    nix-build --log-format bar-with-logs
}

default_src_install () {
    # Create a gcroot
    mkdir -p "${DESTDIR}/nix/var/nix/gcroots/package"
    ln -s "$(readlink result)" "${DESTDIR}/nix/var/nix/gcroots/package/${pkg}"
}
