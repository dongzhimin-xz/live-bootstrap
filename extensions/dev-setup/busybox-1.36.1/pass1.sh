src_configure() {
    mv config .config
}

src_install() {
    make CONFIG_PREFIX=${DESTDIR}/usr install
}
