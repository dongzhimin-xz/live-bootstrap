# musl libc chooses not to provide sys/queue.h
# We use the one provided by Alpine Linux (which uses musl as well) and install it to /usr/include/sys/queue.h

noextract="queue.h" # Don't try to unpack the downloaded header file as a tarball
dirname="." # No unpacked tarball to cd into

src_compile() {
    : # Nothing to compile here
}

src_install() {
    install -Dm644 queue.h "${DESTDIR}/usr/include/sys/queue.h"
}
