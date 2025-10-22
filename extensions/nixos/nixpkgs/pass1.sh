src_unpack () {
    mkdir -p ${pkg}
}

src_configure () {
    :
}

src_compile () {
    filename=$(head -n1 ../../sources | awk '{print $3}')
    nix-channel --add "file://${DISTFILES}/${filename}" nixpkgs
    nix-channel --update
}

src_install () {
    mkdir -p "${DESTDIR}/nix/var/nix/gcroots/package"
    ln -s "$(readlink -f /nix/var/nix/profiles/per-user/root/channels/nixpkgs)" "${DESTDIR}/nix/var/nix/gcroots/package/${pkg}"
}
