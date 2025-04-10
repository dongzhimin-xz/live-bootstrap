src_compile() {
    PYTHONPATH="$PYTHONPATH:$(realpath ../build-1.2.2/src):$(realpath ./src)" python -m build --wheel --no-isolation --skip-dependency-check
}

src_install() {
    BUILDDIR=${base_dir}/build/${dirname}
    SITE_PACKAGES=${DESTDIR}$(python -c "import site; print(site.getsitepackages()[0])")
    mkdir -p ${SITE_PACKAGES}
    cd ${SITE_PACKAGES}
    unzip ${BUILDDIR}/dist/pyproject_hooks-1.2.0-py3-none-any.whl
    rm -rf pyproject_hooks-1.2.0.dist-info
    cd ${BUILDDIR}
}
