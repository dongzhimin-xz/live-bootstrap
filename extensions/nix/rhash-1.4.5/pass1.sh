src_configure() {
    ./configure --prefix=/usr --sysconfdir=/etc
}

src_install() {
    make DESTDIR="${DESTDIR}" install
    make -C librhash DESTDIR="${DESTDIR}" install-lib-headers install-lib-shared install-so-link 
}

