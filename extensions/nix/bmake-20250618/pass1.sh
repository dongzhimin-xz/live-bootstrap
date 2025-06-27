src_prepare() {
    default_src_prepare

    rm -f /makefile # The bmake build process will try to load the makefile in the root directory and fail (because it is a gnu makefile).

    # Some tests fail because of musl. See https://gitlab.alpinelinux.org/alpine/aports/-/blob/bae5989ba14c46a0dbd0ea5154445c2f5653ca16/community/bmake/APKBUILD
    patch -p1 < ../separate-tests.patch
}

src_configure() {
    ./boot-strap --with-default-sys-path=/usr/share/mk op=configure
}

src_compile() {
    ./boot-strap op=build
}

src_install() {
    ./boot-strap --prefix=/usr -with-mksrc=/usr/share/mk --install-destdir="${DESTDIR}" op=install
}

