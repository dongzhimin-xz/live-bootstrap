# SPDX-FileCopyrightText: 2021-22 fosslinux <fosslinux@aussies.space>
#
# SPDX-License-Identifier: GPL-3.0-or-later

# This is basically a 1:1 copy of the OpenSSL build script from base live-bootstrap.
# Only the configure step was updated

src_prepare() {
    default

    find . -name build.info -exec grep 'GENERATE\[' {} \; | sed 's/.*\[//' | sed 's/\].*$//' | xargs -I{} find . -name {} -delete
}

# -DOPENSSL_NO_SECURE_MEMORY is needed, because otherwise openssl triest to use asm/mman.h which live-bootstrap deletes from the kernel headers
src_configure() {
    CFLAGS="-latomic" ./config --prefix="${PREFIX}" \
        --libdir="${LIBDIR}" \
        -DOPENSSL_NO_SECURE_MEMORY \
        shared linux-generic32
}

src_compile() {
    declare -x SOURCE_DATE_EPOCH=1638831119
    default
}

src_install() {
    default

    rm -r "${DESTDIR}${PREFIX}/share/doc/openssl/html/man"{1,3,5,7}
    rm -r "${DESTDIR}${PREFIX}/share/man/man"{1,3,5,7}
    rm -r "${DESTDIR}${PREFIX}/ssl/misc"
}
