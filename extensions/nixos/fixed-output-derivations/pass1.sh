src_unpack () {
    mkdir -p "${pkg}"
    tar -xf "${DISTFILES}/fixed-output-derivations.tar.xz" -C "${pkg}"
}

src_configure () {
    :
}

src_compile () {
    :
}

src_install () {
    nix copy --max-jobs 1 --from "file://$PWD" --no-check-sigs --all
    mkdir -p "${DESTDIR}/nix/var/nix/gcroots/fixed-output"
    for narinfo in *.narinfo; do
        drv=$(cat $narinfo | grep '^StorePath:' | awk '{print $2}')
        ln -s "$drv" "${DESTDIR}/nix/var/nix/gcroots/fixed-output/$(basename $drv)"
    done
}
