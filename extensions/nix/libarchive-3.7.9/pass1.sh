src_configure () {
    cmake -S . -B build -G Ninja \
        -D CMAKE_INSTALL_PREFIX=/usr \
        -D BUILD_SHARED_LIBS=OFF
}

src_compile () {
    cmake --build build
}

src_install () {
    DESTDIR="${DESTDIR}" cmake --install build
}

src_postprocess() {
    mkdir -p "${DESTDIR}${LIBDIR}/pkgconfig"

    # There is a pkgconfig file in /usr/lib/i386... already, but we need pkg-config to find out rebuilt version instead
    install -Dm644 "${DESTDIR}/usr/lib/pkgconfig/libarchive.pc" "${DESTDIR}${LIBDIR}/pkgconfig/libarchive.pc"
    install -Dm644 "${DESTDIR}/usr/lib/libarchive.a" "${DESTDIR}${LIBDIR}/libarchive.a"

    default
}
