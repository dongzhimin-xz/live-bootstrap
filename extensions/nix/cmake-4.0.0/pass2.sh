# Limit number of jobs to fit in 32-bit RAM constraints
MAX_JOBS=8
CORES=$(nproc)
JOBS=$(( $CORES < $MAX_JOBS ? $CORES : $MAX_JOBS ))

src_configure() {
    ./bootstrap --prefix=/usr --no-qt-gui --no-system-libs --parallel=$JOBS --generator=Ninja -- --install-prefix=/usr
}

src_compile () {
    cmake --build .
}

src_install () {
    DESTDIR="${DESTDIR}" cmake --install .
}
