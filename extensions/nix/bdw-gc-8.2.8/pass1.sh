src_configure () {
    CFLAGS="-latomic" CXXFLAGS="-latomic" cmake -B build -S . -G Ninja \
        -D BUILD_SHARED_LIBS=OFF \
        -D CMAKE_INSTALL_PREFIX=/usr \
        -D CMAKE_INSTALL_LIBDIR=${LIBDIR} \
        -D enable_cplusplus=ON \
        -D build_tests=OFF
}

src_compile () {
    cmake --build build
}

src_install () {
    DESTDIR="${DESTDIR}" cmake --install build
}
