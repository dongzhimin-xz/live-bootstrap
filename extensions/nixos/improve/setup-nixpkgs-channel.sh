# Create a channel for the nixpkgs supplied with the bootstrap files so that it can be imported as usual

echo "Copying nixpkgs to /nix/store"
nixpkgs=$(nix-store --add "${SRCDIR}/nixpkgs")

# Create a channels derivation
echo "Creating nixpkgs channel"
tmp_channels="$(mktemp -d)"
ln -s ${nixpkgs} "${tmp_channels}/nixpkgs"
channels=$(nix-store --add "$tmp_channels")

# Set the channels for the root user
echo "Registering channels"
nix-env --set --profile /nix/var/nix/profiles/per-user/root/channels $channels

# List all channel generations to see that it worked. Pipe through cat to prevent it from using the whole terminal
nix-env --list-generations --profile /nix/var/nix/profiles/per-user/root/channels | cat -
