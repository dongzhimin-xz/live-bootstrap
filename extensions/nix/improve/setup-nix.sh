echo "Writing /etc/nix/nix.conf"
mkdir -p /etc/nix

cpus=$(nproc)
jobs=2
cores=0
jobs=$(( jobs + 1))
while (( cores < 1 )); do
    jobs=$(( jobs - 1 ))
    cores=$(( cpus / jobs ))
done

cat <<EOF >/etc/nix/nix.conf
system = i686-linux
cores = ${cores}
max-jobs = ${jobs}
allowed-users = *
auto-optimise-store = true
require-sigs = true
sandbox = true
sandbox-fallback = false
system-features = nixos-test benchmark big-parallel kvm
substituters =
trusted-public-keys =
trusted-substituters =
trusted-users = root
experimental-features = nix-command flakes
EOF

echo "Creating /nix"
install -dm0755 /nix

echo "Creating group nixbld"
groupadd --system --gid 30000 nixbld

install -dm0755 /var/empty
for i in $(seq 1 $(nproc)); do
    echo "Creating user nixbld$i"
    useradd -u $((30000 + i)) -g nixbld -G nixbld -d /var/empty -s /usr/sbin/nologin nixbld$i
done
