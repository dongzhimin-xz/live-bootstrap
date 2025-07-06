src_install() {
    make PREFIX="${DESTDIR}/usr" install
    install -Dm644 bzip2.pc "${DESTDIR}/usr/lib/pkgconfig/bzip2.pc"
}
