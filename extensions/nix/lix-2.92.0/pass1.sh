src_configure() {
    sed -i "s/^project('lix', 'cpp', 'rust',\$/project('lix', 'cpp',/" meson.build
    meson setup build \
        --prefer-static \
        --buildtype release \
        --pkg-config-path /usr/lib/i386-unknown-linux-musl/pkgconfig \
        -D enable-tests=false \
        -D enable-docs=false \
        -D internal-api-docs=disabled
}
