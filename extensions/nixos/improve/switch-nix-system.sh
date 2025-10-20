# Changes the system from i686 to x86_64 in nix.conf
sed -i -E 's/(system ?= ?)i686-linux/\1x86_64-linux/' /etc/nix/nix.conf
