src_configure () {
    cmake -S . -B build -G Ninja --install-prefix=/usr \
        -DCPPDAP_USE_EXTERNAL_NLOHMANN_JSON_PACKAGE=ON \
        -DBUILD_SHARED_LIBS=ON
}

src_compile () {
    cmake --build build
}

src_install () {
    DESTDIR="${DESTDIR}" cmake --install build
}
