src_configure () {
    ./autogen.sh
    ./configure --prefix=/usr
}

src_compile () {
    make
}
