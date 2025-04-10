src_compile () {
    python -m build --no-isolation
}

src_install () {
    python -m installer --destdir="${DESTDIR}" dist/wheel-0.45.1-py3-none-any.whl
}
