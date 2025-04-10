src_compile () {
    make -f unix/Makefile \
        prefix=/usr \
        unzips
}

src_install () {
    make -f unix/Makefile \
        prefix="${DESTDIR}/usr" \
        install
}
