src_configure() {
    cmake -B build -S . -G Ninja \
        -D CMAKE_INSTALL_PREFIX=/usr \
        -D CMAKE_BUILD_TYPE=Release \
        -D PEGTL_INSTALL_DOC_DIR=share/doc/pegtl \
        -D PEGTL_INSTALL_CMAKE_DIR=lib/cmake/pegtl \
        -D PEGTL_BUILD_EXAMPLES=OFF \
        -D PEGTL_BUILD_TESTS=OFF
}

src_compile() {
    cmake --build build
}

src_install() {
    DESTDIR="${DESTDIR}" cmake --install build
}
