src_compile () {
    python -m build --no-isolation
    python -m build --no-isolation flit_core
}

src_install () {
    python -m installer --destdir="${DESTDIR}" flit_core/dist/flit_core-3.11.0-py3-none-any.whl
    python -m installer --destdir="${DESTDIR}" dist/flit-3.11.0-py3-none-any.whl
}
