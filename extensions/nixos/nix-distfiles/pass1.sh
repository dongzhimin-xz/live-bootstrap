src_unpack () {
    mkdir -p "${pkg}"
}

src_configure () {
    :
}

src_compile () {
    :
}

src_install () {
    mkdir -p "${DESTDIR}/nix/var/nix/gcroots/distfiles"
    for file in $(cat ${SRCDIR}/${pkg}/sources | awk '{print $3}' | sort -u); do
        cp "${DISTFILES}/$file" "/tmp/${file:33}"
        nix-store --add-fixed sha256 "/tmp/${file:33}"
        rm "/tmp/${file:33}"
        ln -s "/nix/store/${file}" "${DESTDIR}/nix/var/nix/gcroots/distfiles/${file}"
    done
}
