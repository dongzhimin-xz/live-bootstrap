src_compile() {
    ./configure.py --bootstrap
}

src_install() {
    install -m755 -D ninja "${DESTDIR}/usr/bin/ninja"
}
