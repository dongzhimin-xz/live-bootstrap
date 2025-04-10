src_compile() {
    cd flit_core
    python -m flit_core.wheel
}

src_install() {
    python bootstrap_install.py dist/flit_core-3.11.0-py3-none-any.whl --installdir "$DESTDIR/usr/lib/python3.11/site-packages"
}
