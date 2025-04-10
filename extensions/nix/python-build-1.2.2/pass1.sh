src_compile() {
    PYTHONPATH="$PYTHONPATH:$(realpath ./src)" python -m build --wheel --no-isolation --skip-dependency-check
}

src_install() {
    BUILDDIR=${base_dir}/build/${dirname}
    SITE_PACKAGES=${DESTDIR}$(python -c "import site; print(site.getsitepackages()[0])")
    mkdir -p ${SITE_PACKAGES}
    cd ${SITE_PACKAGES}
    unzip ${BUILDDIR}/dist/build-1.2.2-py3-none-any.whl
    rm -rf build-1.2.2.dist-info
    cd ${BUILDDIR}
}
