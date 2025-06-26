src_configure () {
    CFLAGS="-latomic" CXXFLAGS="-latomic" cmake -B build -S . -G Ninja \
        -D BUILD_SHARED_LIBS=OFF \
        -D CMAKE_INSTALL_PREFIX=/usr \
        -D CMAKE_INSTALL_LIBDIR=${LIBDIR} \
        -D enable_cplusplus=ON \
        -D build_tests=ON
}

src_compile () {
    cmake --build build

    pushd build
    ctest --build-config Release -V
    popd
}

src_install () {
    DESTDIR="${DESTDIR}" cmake --install build
}
