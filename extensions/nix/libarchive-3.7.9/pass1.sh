src_configure () {
    cmake -S . -B build -G Ninja \
        -D CMAKE_INSTALL_PREFIX=/usr
}

src_compile () {
    cmake --build build
}

src_install () {
    DESTDIR="${DESTDIR}" cmake --install build
}
