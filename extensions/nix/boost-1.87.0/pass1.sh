b2_opts="
        variant=release \
        threading=multi \
        runtime-link=shared \
        link=shared \
        toolset=gcc \
        cxxstd=23 \
        python=3.11 \
        boost.stacktrace.from_exception=off \
        --layout=system \
        --without-graph_parallel \
        --without-mpi
    "

src_compile () {
    ./bootstrap.sh --with-toolset=gcc --with-icu --with-python=python3

    ./b2 \
        $b2_opts \
        --prefix=/usr

}

src_install () {
    ./b2 \
        $b2_opts \
        --prefix="${DESTDIR}/usr" \
        install
}
