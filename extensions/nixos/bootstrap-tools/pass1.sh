. "$SRCDIR/nix-build-helper.sh"

src_compile () {
    # This build has to happen on a tmpfs, because otherwise somethimes make thinks the configure scripts are out of date
    # and attempts to rebuild them with autoconf, which isn't available yet (race condition in the file system or something?)
    # TARBALL_SOURCE_PATH is used to overwrite the "download" URL for the few fetchtarball calls we couldn't get rid of
    # Set max-jobs to 1, to avoid the tmpfs from running full
    TARBALL_SOURCE_PATH="${DISTFILES}" nix-build -v --log-format bar-with-logs --max-jobs 1
}
