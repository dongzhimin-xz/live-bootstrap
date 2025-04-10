src_compile () {
    python -m build --no-isolation
}

src_install () {
    python -m installer --destdir="${DESTDIR}" dist/packaging-24.2-py3-none-any.whl
}
