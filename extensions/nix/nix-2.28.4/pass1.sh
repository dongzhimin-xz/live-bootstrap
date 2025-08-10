src_configure() {
    CXXFLAGS="-latomic" meson setup build \
        --prefix "${PREFIX}" \
        --buildtype release \
        --pkg-config-path ${LIBDIR}/pkgconfig \
        -D prefer_static=true \
        -D default_library=static \
        -D default_both_libraries=static \
        -D libstore:seccomp-sandboxing=enabled \
        -D libstore:sandbox-shell=/bin/sh \
        -D libcmd:markdown=disabled \
        -D bindings=false \
        -D unit-tests=false
}

src_compile() {
    meson compile -C build
}

src_install() {
    meson install -C build --destdir "${DESTDIR}"
}
