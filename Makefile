HOST_IP ?= $(shell ip -o -4 addr show | awk '$$2 != "lo" {print $$4; exit}' | cut -d/ -f1)

ROOTFS_SIZE ?= 32G

QEMU ?= qemu-system-x86_64
QEMU_OPTS_EXTRA ?=
QEMU_OPTS ?= -enable-kvm -M kernel-irqchip=split -m 16384M -smp 16 -cpu host -nic user,ipv6=off,model=e1000 -serial stdio -vnc 127.0.0.1:99 $(QEMU_OPTS_EXTRA)

target/rootfs/live-bootstrap.qcow2: target/init.img target/rootfs
	rm -f target/rootfs/.live-bootstrap.qcow2
	qemu-img create -f qcow2 target/rootfs/.live-bootstrap.qcow2 $(ROOTFS_SIZE)
	qemu-system-x86_64 $(QEMU_OPTS) -drive file=target/init.img,format=raw -drive file=target/rootfs/.live-bootstrap.qcow2,format=qcow2
	mv target/rootfs/.live-bootstrap.qcow2 target/rootfs/live-bootstrap.qcow2

target/init.img: distfiles
	./rootfs.py --bare-metal --target target -m http://$(HOST_IP):8000

distfiles:
	mkdir -p distfiles
	bash mirror.sh distfiles
	bash download-distfiles.sh

target/rootfs:
	mkdir -p target/rootfs
