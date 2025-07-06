src_configure () {
    ./autogen.sh
    ./configure \
        --prefix=/usr \
        --disable-dlang \
        --disable-golang \
        --disable-haskell \
        --disable-java \
        --disable-js \
        --disable-ocaml \
        --disable-python \
        --disable-rust \
        --disable-vlang \
        --disable-zig
}
