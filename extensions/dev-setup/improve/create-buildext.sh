echo "Installing /usr/bin/buildext"
cat <<EOF >/usr/bin/buildext
#!/usr/bin/env bash
set -e
mkdir -p /mnt
umount /mnt || true
mount /dev/sdb /mnt
/mnt/run.sh
EOF
chmod +x /usr/bin/buildext
