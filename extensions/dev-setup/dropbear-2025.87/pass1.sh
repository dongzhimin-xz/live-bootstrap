PROGRAMS="dropbear dropbearkey scp"

src_configure() {
    autoreconf
    autoheader
    ./configure \
        --bindir=/usr/bin \
        --prefix=/usr \
        --sbindir=/usr/bin \
        --disable-harden # requires glibc, but live-bootstrap uses musl
}

src_compile() {
    make PROGRAMS="${PROGRAMS}" SCPPROGRESS=1
}

src_install() {
    make install PROGRAMS="${PROGRAMS}" DESTDIR="${DESTDIR}"

    mkdir -p "${DESTDIR}/etc/dropbear"

    install -Dm755 "S10-dropbear.sh" "${DESTDIR}/etc/init.d/S10-dropbear"
}
