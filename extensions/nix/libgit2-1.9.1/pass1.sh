src_configure() {
    CFLAGS="-latomic" cmake -S . -B build -G Ninja \
        -D CMAKE_BUILD_TYPE=None \
        -D CMAKE_INSTALL_PREFIX=/usr \
        -D BUILD_SHARED_LIBS=OFF \
        -D REGEX_BACKEND=regcomp \
        -W no-dev
}

src_compile() {
    cmake --build build
}

src_install() {
    DESTDIR="${DESTDIR}" cmake --install build
}
