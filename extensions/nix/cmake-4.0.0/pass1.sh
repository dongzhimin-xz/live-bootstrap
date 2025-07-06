src_configure() {
    ./bootstrap --prefix=/usr --no-qt-gui --no-system-libs --generator=Ninja -- --install-prefix=/usr
}

src_compile () {
    ninja
}

src_install () {
    DESTDIR="${DESTDIR}" ninja install
}
