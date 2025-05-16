src_configure () {
    cmake -S . -B build -G Ninja \
        -D CMAKE_BUILD_TYPE=Release \
        -D CMAKE_INSTALL_PREFIX=/usr \
        -D CMAKE_INSTALL_LIBDIR="${LIBDIR}" \
        -D BUILD_SHARED_LIBS=True
}

src_compile () {
    cmake --build build
}

src_install () {
    DESTDIR="${DESTDIR}" cmake --install build
}
