HOST_IP ?= $(shell ip -o -4 addr show | awk '$$2 != "lo" {print $$4; exit}' | cut -d/ -f1)

# ROOTFS_SIZE ?= 32G

MIRROR_PORT ?= 8000

QEMU ?= qemu-system-x86_64
QEMU_CPU ?= host
QEMU_RAM ?= 16384M
QEMU_CORES ?= 12
QEMU_DISPLAY ?= -display curses -spice addr=127.0.0.1,port=5999,disable-ticketing=on
QEMU_OPTS_EXTRA ?=
QEMU_OPTS ?= -enable-kvm -M kernel-irqchip=split -m $(QEMU_RAM) -smp $(QEMU_CORES) -cpu $(QEMU_CPU) -nic user,ipv6=off,model=e1000 -serial vc $(QEMU_OPTS_EXTRA)

boot-dev: target/rootfs/dev.qcow2
	$(QEMU) $(QEMU_OPTS) -drive file=target/rootfs/dev.qcow2,format=qcow2 $(QEMU_DISPLAY)

target/rootfs/dev.qcow2: target/rootfs/live-bootstrap.qcow2
	rm -f target/rootfs/.dev.qcow2
	qemu-img create -f qcow2 -b live-bootstrap.qcow2 -F qcow2 target/rootfs/.dev.qcow2
	mv target/rootfs/.dev.qcow2 target/rootfs/dev.qcow2

target/rootfs/live-bootstrap.qcow2: target/init.img
	if [ -f target/rootfs/live-bootstrap.qcow2 ]; then echo "live-bootstrap.qcow2 already exists"; exit 1; fi
	$(MAKE) start-mirror
	rm -f target/rootfs/.live-bootstrap.qcow2
	qemu-img convert -O qcow2 target/init.img target/rootfs/.live-bootstrap.qcow2
	$(QEMU) $(QEMU_OPTS) -drive file=target/rootfs/.live-bootstrap.qcow2,format=qcow2 $(QEMU_DISPLAY)
	mv target/rootfs/.live-bootstrap.qcow2 target/rootfs/live-bootstrap.qcow2

target/init.img: distfiles
	rm -rf target/init.img target/init
	./rootfs.py --bare-metal --target target -m http://$(HOST_IP):$(MIRROR_PORT)

distfiles:
	mkdir -p distfiles
	bash mirror.sh distfiles
	bash download-distfiles.sh

# Local mirror

.PHONY: start-mirror
start-mirror: stop-mirror distfiles
	python3 -m http.server $(MIRROR_PORT) --directory distfiles & echo $$! > mirrorstate/.mirror.pid
	sleep .5
	curl -s http://$(HOST_IP):$(MIRROR_PORT)/ >/dev/null

.PHONY: stop-mirror
stop-mirror:
	if [ -f mirrorstate/.mirror.pid ]; then kill `cat mirrorstate/.mirror.pid` || true; rm mirrorstate/.mirror.pid; fi

# Cleanup

.PHONY: clean
clean: stop-mirror
	rm -rf target

.PHONY: full-clean
full-clean: clean
	rm -rf distfiles mirrorstate
