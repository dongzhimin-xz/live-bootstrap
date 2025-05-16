src_configure() {
    sed -i "s/^project('lix', 'cpp', 'rust',\$/project('lix', 'cpp',/" meson.build
    meson setup build
}
