# Limit number of jobs to fit in 32-bit RAM constraints
MAX_JOBS=8
CORES=$(nproc)
JOBS=$(( $CORES < $MAX_JOBS ? $CORES : $MAX_JOBS ))

src_configure () {
    ./autogen.sh
    ./configure --prefix=/usr
}

src_compile () {
    make -j$JOBS
}
