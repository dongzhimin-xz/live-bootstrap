. "$SRCDIR/nix-build-helper.sh"

src_install () {
    default

    # Install the new nix to the system
    mkdir -p "${DESTDIR}/usr"
    cp -vr result/. "${DESTDIR}/usr"
}
