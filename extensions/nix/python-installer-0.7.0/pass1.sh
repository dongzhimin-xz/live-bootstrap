src_compile () {
    python -m build --wheel --no-isolation
}

src_install () {
    PYTHONPATH="$PYTHONPATH:$(realpath ./src)" python -m installer --destdir="${DESTDIR}" dist/installer-0.7.0-py3-none-any.whl
}
