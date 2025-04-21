src_configure () {
    cmake -B build -S . -G Ninja --install-prefix=/usr
}

src_compile () {
    cmake --build build
}

src_install () {
    DESTDIR="${DESTDIR}" cmake --install build
}
