src_configure() {
    CFLAGS="-latomic" cmake -S . -B build -G Ninja \
        -D CMAKE_BUILD_TYPE=None \
        -D CMAKE_INSTALL_PREFIX=/usr \
        -D REGEX_BACKEND=regcomp \
        -W no-dev
}

src_compile() {
    cmake --build build
}

src_install() {
    cmake --install build
}
