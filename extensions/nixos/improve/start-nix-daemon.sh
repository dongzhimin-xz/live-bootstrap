pushd /proc
for proc in $(find -maxdepth 1 -type d -regex '\./[0-9]*'); do
    if grep -q 'Name:\s*nix-daemon' $proc/status; then
        kill $(echo $proc | sed 's|^\./||')
    fi
done
popd

NIX_REMOTE="" nix-daemon --daemon &
export NIX_REMOTE=daemon
