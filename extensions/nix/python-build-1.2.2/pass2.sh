src_compile () {
    python -m build --no-isolation
}

src_install () {
    python -m installer --destdir="${DESTDIR}" dist/build-1.2.2-py3-none-any.whl
}
