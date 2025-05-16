src_unpack () {
    unzip "${DISTFILES}/sqlite-src-3490200.zip"
    mv sqlite-src-* "${dirname}"
}

src_configure () {
    export CPPFLAGS="${CPPFLAGS} \
        -DSQLITE_ENABLE_COLUMN_METADATA=1 \
        -DSQLITE_ENABLE_UNLOCK_NOTIFY \
        -DSQLITE_ENABLE_DBSTAT_VTAB=1 \
        -DSQLITE_ENABLE_FTS3_TOKENIZER=1 \
        -DSQLITE_ENABLE_FTS3_PARENTHESIS \
        -DSQLITE_SECURE_DELETE \
        -DSQLITE_ENABLE_STMTVTAB \
        -DSQLITE_ENABLE_STAT4 \
        -DSQLITE_MAX_VARIABLE_NUMBER=250000 \
        -DSQLITE_MAX_EXPR_DEPTH=10000 \
        -DSQLITE_ENABLE_MATH_FUNCTIONS \
        "

    ./configure \
        --prefix=/usr \
        --fts4 \
        --fts5 \
        --rtree \
        --soname=legacy
}

src_compile () {
    make \
        all \
        dbdump dbhash dbtotxt index_usage scrub showdb showjournal showshm showstat4 showwal sqldiff sqlite3_expert sqlite3_rsync
}

src_install () {
    make DESTDIR="${DESTDIR}" install

    install -m755 dbdump dbhash dbtotxt index_usage scrub showdb showjournal showshm showstat4 showwal sqldiff sqlite3_expert sqlite3_rsync \
        "${DESTDIR}/usr/bin"
}
