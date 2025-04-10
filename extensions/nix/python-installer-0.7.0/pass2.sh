src_compile () {
    python -m build --no-isolation
}

src_install () {
    python -m installer --destdir="${DESTDIR}" dist/installer-0.7.0-py3-none-any.whl
}
