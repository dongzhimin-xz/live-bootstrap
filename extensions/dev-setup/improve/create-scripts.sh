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

echo "Installing /root/build.sh"
cat <<EOF >/root/build.sh
#!/usr/bin/env bash

set -e

cd "$(dirname \$0)"

# /steps/env
DISTFILES=\$PWD/distfiles
PREFIX=/usr
BINDIR=\${PREFIX}/bin
INCDIR=\${PREFIX}/include/mes
SRCDIR=\$PWD
TMPDIR=/tmp
PATH=\${BINDIR}:/\${ARCH_DIR}/bin
export PATH=\${PREFIX}/bin
PREFIX=\${PREFIX}
DESTDIR=\${DESTDIR}
DISTFILES=\${DISTFILES}
SRCDIR=\${SRCDIR}
MAKEJOBS=-j\${JOBS}
export HOME=/tmp
export SOURCE_DATE_EPOCH=0
export KBUILD_BUILD_TIMESTAMP='@0'
export SHELL=/usr/bin/bash
DESTDIR=/tmp/destdir
TARGET=i386-unknown-linux-musl
LIBDIR=\${PREFIX}/lib/\${TARGET}

mkdir -p "\${DISTFILES}"

# /steps/bootstrap.cfg
ARCH=x86
ARCH_DIR=x86
FORCE_TIMESTAMPS=False
CHROOT=False
UPDATE_CHECKSUMS=True
JOBS=1
SWAP_SIZE=0
FINAL_JOBS=2
INTERNAL_CI=False
INTERACTIVE=False
BARE_METAL=True
DISK=sdb1
KERNEL_BOOTSTRAP=True
BUILD_KERNELS=False
CONFIGURATOR=False
BUILD_FIWIX=True
CONSOLES=False
BUILD_LINUX=True
JOBS=2

. /steps/helpers.sh

set -x
build "\$1" pass\${2-1}.sh
EOF
chmod +x /root/build.sh
