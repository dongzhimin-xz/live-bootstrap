src_configure() {
    cmake -B build -S . -G Ninja \
        -D CMAKE_BUILD_TYPE=Release \
        -D CMAKE_INSTALL_PREFIX=/usr \
        -D CMAKE_INSTALL_LIBDIR=${LIBDIR} \
        -D CMAKE_POSITION_INDEPENDENT_CODE=True \
        -D BUILD_SHARED_LIBS=On \
        -D RC_ENABLE_EXAMPLES=Off \
        -D RC_ENABLE_TESTS=Off \
        -D RC_INSTALL_ALL_EXTRAS=On
}

src_compile () {
    cmake --build build
}

src_install() {
    DESTDIR="${DESTDIR}" cmake --install build
}
