#! /usr/bin/env nix-shell
#! nix-shell -i bash -p bash -p nix -p jq
set -euo pipefail

cd $(dirname $0)

TEMPDIR=$(mktemp -d)
BINARY_CACHE="${TEMPDIR}/cache"
mkdir -p "${BINARY_CACHE}"

# Use the bootstrap's nixpkgs
NIXPKGS="${TEMPDIR}/nixpkgs"
mkdir -p "${NIXPKGS}"
tar -C "${NIXPKGS}" -xvjf distfiles/nixpkgs-bootstrap.tar.bz2 --strip-components=1
export NIX_PATH=nixpkgs=$(realpath "${NIXPKGS}")

function doExtract() {
    store_derivation=$(nix-instantiate "$@")
    echo "Store-Derivation: ${store_derivation}"

    # Get the mirror list from nixpkgs
    mirror_list=$(nix-instantiate --eval --strict --json '<nixpkgs/pkgs/build-support/fetchurl/mirrors.nix>')
    # Only keep the first mirror per entry
    mirrors=$(echo "$mirror_list" | jq -c 'map_values(.[0])')

    json_all=$(nix derivation show --recursive "$store_derivation")

    # Filter for fixed output derivations we can "just" download
    json=$(echo "$json_all" | jq -c '[values | .[] | select(.outputs.out.hashAlgo == "sha256" and .outputs.out.method == "flat" and ((.env | has("postFetch") | not) or (.env.postFetch == "")) and ((.env | has("url")) or (.env | has("urls"))))]')
    # Replicate each entry for all its URLs
    json=$(echo "$json" | jq -c '[.[] | . as $entry | (.env.urls | split(" ")).[] as $url | $entry | .env.url = $url]')
    # Transform mirror:// URLs
    json=$(echo "$json" | jq -c '[.[] | .env.url = if (.env.url | startswith("mirror://")) then ($mirrors.[(.env.url | split("/"))[2]]) + (.env.url | sub("mirror://[^/]+/"; "")) else .env.url end]' --argjson mirrors "$mirrors")
    # Set unique filenames for everything to avoid naming conflicts
    json=$(echo "$json" | jq -c '[.[] | .storename = (.outputs.out.path | ltrimstr("/nix/store/"))]')

    echo "$json" | jq -r '.[] | "\(.env.url) \(.outputs.out.hash) \(.storename)"' | sort -u >> ../nix-distfiles/sources

    # mkdir -p files
    # echo "$json" | jq -r '.[] | "test -e \(.outputs.out.path) || (cp ${DISTFILES}/\(.storename) /tmp/\(.name) && nix-store --add-fixed \(.outputs.out.hashAlgo) /tmp/\(.name) && rm /tmp/\(.name))"' > ../improve/import-distfiles.sh

    # Find all the other fixed-output derivations (fetchtarball, fetchpatch, fetchgit, etc)
    json=$(echo "$json_all" | jq -c '[to_entries | .[] | select((.value.outputs.out | has("hash")) and (.value.outputs.out | has("hashAlgo")) and (((.value.env | has("url") | not) and (.value.env | has("urls") | not)) or .value.outputs.out.hashAlgo != "sha256" or .value.outputs.out.method != "flat" or ((.value.env | has("postFetch")) and .value.env.postFetch != "")) )]')
    # echo "$json" | jq -r '.[] | "    ln -s \"\(.value.outputs.out.path)\" \"${DESTDIR}/nix/var/nix/gcroots/fixed-output/$(basename \(.value.outputs.out.path))\""' >> ../fixed-output-derivations/pass1.sh
    if ! nix-store --log-format bar-with-logs --keep-going --realize $(echo "$json" | jq -r '.[] | .value.outputs.out.path'); then
        nix-store --log-format bar-with-logs --realize $(echo "$json" | jq -r '.[] | .key')
    fi

    nix copy --to "file://$BINARY_CACHE" $(echo "$json" | jq -r '.[] | .value.outputs.out.path')
}

rm -f ../nix-distfiles/sources

for pkg in *; do
    if [ -f "$pkg/files/default.nix" ]; then
        pushd $pkg
        doExtract files/default.nix
        popd
    fi
done

PACKED_CACHE=distfiles/fixed-output-derivations.tar.xz
mkdir -p "$(dirname "$PACKED_CACHE")"
tar --owner=0 --group=0 --mtime='@0' -cJvf "$PACKED_CACHE" -C "$BINARY_CACHE" .
rm -rf "$TEMPDIR"
shasum=$(sha256sum "$PACKED_CACHE")
echo "file://../${PACKED_CACHE} $(echo "$shasum" | awk '{print $1}') $(basename $(echo "$shasum" | awk '{print $2}'))" > fixed-output-derivations/sources

# Deduplicate sources
cat nix-distfiles/sources | sort -u > nix-distfiles/.sources
mv -f nix-distfiles/.sources nix-distfiles/sources
