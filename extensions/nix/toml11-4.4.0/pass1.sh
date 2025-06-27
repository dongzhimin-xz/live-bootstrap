src_configure() {
    cmake -B build -S . -G Ninja \
        -D CMAKE_BUILD_TYPE=Release \
        -D CMAKE_INSTALL_PREFIX=/usr
}

src_compile() {
    cmake --build build
}

src_install() {
    DESTDIR="${DESTDIR}" cmake --install build
}
