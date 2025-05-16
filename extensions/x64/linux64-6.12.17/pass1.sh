src_prepare() {
    default

    mv config .config

    # Remove shipped files
    find . -name "*_shipped*" -delete
}


src_compile() {
    make "${MAKEJOBS}" ARCH=x64 prepare

    PATH="${PWD}/usr:${PATH}" make "${MAKEJOBS}" ARCH=x64 -o bzImage
}
