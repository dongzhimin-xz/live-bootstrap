src_configure() {
    cmake -S c -B build -G Ninja \
        -W no-dev \
        -D CMAKE_BUILD_TYPE=None \
        -D CMAKE_INSTALL_PREFIX=/usr \
        -D BLAKE3_USE_TBB=0
}

src_compile() {
    cmake --build build
}

src_install() {
    DESTDIR="${DESTDIR}" cmake --install build
}
