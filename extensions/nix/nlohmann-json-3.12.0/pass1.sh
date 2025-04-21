src_configure () {
    CXXFLAGS="-latomic" cmake -B build -S . -G Ninja \
		-D CMAKE_BUILD_TYPE=None \
		-D CMAKE_INSTALL_PREFIX=/usr \
		-D CMAKE_INSTALL_LIBDIR=lib \
		-D JSON_MultipleHeaders=ON
}

src_compile () {
    cmake --build build
}

src_install () {
    DESTDIR="${DESTDIR}" cmake --install build
}
