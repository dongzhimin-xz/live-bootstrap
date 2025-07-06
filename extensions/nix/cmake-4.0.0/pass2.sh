src_configure() {
    ./bootstrap --prefix=/usr --no-qt-gui --no-system-libs --generator=Ninja -- --install-prefix=/usr
}

src_compile () {
    cmake --build .
}

src_install () {
    DESTDIR="${DESTDIR}" cmake --install .
}
