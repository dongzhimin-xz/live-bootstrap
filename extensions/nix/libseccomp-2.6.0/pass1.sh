src_configure () {
    autoreconf -fiv
    ./configure --prefix=/usr
}
