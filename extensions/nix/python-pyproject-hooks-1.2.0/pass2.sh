src_compile () {
    python -m build --no-isolation
}

src_install () {
    python -m installer --destdir="${DESTDIR}" dist/pyproject_hooks-1.2.0-py3-none-any.whl
}
