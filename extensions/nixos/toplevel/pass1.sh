. "$SRCDIR/nix-build-helper.sh"

src_install () {
    default

    install -Dm644 configuration.nix "${DESTDIR}/etc/nixos/configuration.nix"

    touch "${DESTDIR}/etc/NIXOS"

    # Keep the persistent config and the steps directory, we still need bootstrap.cfg
    echo "/etc/nixos" > "${DESTDIR}/etc/NIXOS_LUSTRATE"
    echo "/steps/bootstrap.cfg" >> "${DESTDIR}/etc/NIXOS_LUSTRATE"
}
