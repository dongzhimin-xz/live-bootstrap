src_configure () {
    ./autogen.sh -s
    ./configure \
        --prefix=/usr \
        --disable-ssp # Not ideal, but from what I found, getting the stackprotector to work would require rebuilding gcc
}

src_compile () {
    make
}

src_install () {
    make DESTDIR="${DESTDIR}" install
}
