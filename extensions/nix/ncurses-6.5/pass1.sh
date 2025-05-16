src_configure () {
    export CFLAGS="${CFLAGS} -std=gnu17"
    # Explicitly set the linker, because otherwise binaries like clear will not find libncursesw.so
    export LDFLAGS="-Wl,--dynamic-linker=/usr/lib/ld-musl-i386.so.1"

    ./configure \
        --prefix=/usr \
        --disable-root-access \
        --disable-root-environ \
        --disable-setuid-environ \
        --enable-widec \
        --enable-pc-files \
        --with-cxx-binding \
        --with-cxx-shared \
        --with-pkg-config-libdir=/usr/lib/pkgconfig \
        --with-shared \
        --with-versioned-syms \
        --with-xterm-kbs=del \
        --without-ada
}

src_compile () {
    make
}

src_install () {
    make DESTDIR="${DESTDIR}" install

    # fool packages looking to link to non-wide-character ncurses libraries
    for lib in ncurses ncurses++ form panel menu; do
        echo "INPUT(-l${lib}w)" > "${DESTDIR}/usr/lib/lib${lib}.so"
        ln -sv ${lib}w.pc "${DESTDIR}/usr/lib/pkgconfig/${lib}.pc"
    done

    # some packages look for -lcurses during build
    echo "INPUT(-lncursesw)" > "${DESTDIR}/usr/lib/libcursesw.so"
    ln -sv libncurses.so "${DESTDIR}/usr/lib/libcurses.so"

    # tic and ticinfo functionality is built in by default
    # make sure that anything linking against it links against libncursesw.so instead
    for lib in tic tinfo; do
        echo "INPUT(libncursesw.so.6)" > "${DESTDIR}/usr/lib/lib${lib}.so"
        ln -sv libncursesw.so.6 "${DESTDIR}/usr/lib/lib${lib}.so.6"
        ln -sv ncursesw.pc "${DESTDIR}/usr/lib/pkgconfig/${lib}.pc"
    done
}
