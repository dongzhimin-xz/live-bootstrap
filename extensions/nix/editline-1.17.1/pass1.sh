src_configure() {
    autoreconf -W portability -visfm
    ./configure --prefix=/usr
}
