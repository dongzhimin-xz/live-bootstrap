src_configure() {
    autoconf
    ./configure --prefix=/usr --with-libpcre2
}

src_compile() {
    make all
}

src_install() {
    make DESTDIR="${DESTDIR}" install
}

