src_configure () {
    CXXFLAGS="-latomic" cmake -B build -S . -G Ninja \
        -D BUILD_SHARED_LIBS=ON \
        -D CMAKE_BUILD_TYPE=None \
        -D CMAKE_INSTALL_PREFIX=/usr \
        -D CMAKE_POLICY_VERSION_MINIMUM=3.5 \
        -W no-dev
}

src_compile () {
    cmake --build build
}

src_install () {
    DESTDIR="${DESTDIR}" cmake --install build
}
