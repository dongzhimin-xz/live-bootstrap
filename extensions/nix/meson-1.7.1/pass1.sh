src_compile () {
    python -m build --no-isolation
}

src_install () {
    python -m installer --destdir="${DESTDIR}" dist/meson-1.7.1-py3-none-any.whl
}
