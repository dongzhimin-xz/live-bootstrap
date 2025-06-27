src_configure() {
    ./configure PREFIX=/usr LIBDIR="${LIBDIR}"
}

src_compile() {
    bmake
}

src_install() {
    bmake DESTDIR="${DESTDIR}" install install_lib_common install_shared
}
