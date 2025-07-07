export PATH := $(PATH):/usr/sbin
comma = ,

QEMU ?= qemu-system-x86_64
QEMU_IMG ?= qemu-img
MKE2FS ?= mke2fs
DD ?= dd

QEMU_CPU ?= host
QEMU_RAM ?= 4096M
QEMU_CORES ?= 12
QEMU_PORT_SPICE ?= 5999
QEMU_PORT_SSH ?= 5922
QEMU_SERIAL ?= -serial vc
QEMU_DISPLAY ?= -display curses -spice addr=127.0.0.1,port=$(QEMU_PORT_SPICE),disable-ticketing=on
QEMU_OPTS_EXTRA ?=
QEMU_OPTS ?= -enable-kvm -m $(QEMU_RAM) -smp $(QEMU_CORES) -cpu $(QEMU_CPU) -nic user,ipv6=off,model=e1000,hostfwd=tcp::$(QEMU_PORT_SSH)-:22 $(QEMU_SERIAL) $(QEMU_DISPLAY) $(QEMU_OPTS_EXTRA)

IMAGE_SIZE ?= 256G

BOOTSTRAP_IMAGE ?= live-bootstrap.qcow2
BOOTSTRAP_IMAGE_FILE = target/rootfs/$(BOOTSTRAP_IMAGE)
BOOTSTRAP_ARGS ?=

DEV_SUFFIX ?=
DEV_BASE ?= $(BOOTSTRAP_IMAGE)
DEV_IMAGE_FILE = target/rootfs/dev$(if $(DEV_SUFFIX),-$(DEV_SUFFIX),).qcow2
EXT ?=


boot-dev: $(DEV_IMAGE_FILE) $(if $(EXT),target/ext/$(EXT).img,)
	$(QEMU) $(QEMU_OPTS) \
		-drive file=$(DEV_IMAGE_FILE),format=qcow2 \
		$(if $(EXT),-drive file=target/ext/$(EXT).img$(comma)format=raw,) \

target/ext/%.img: $(shell find extensions/common extensions/$* -type f)
	mkdir -p "target/ext/$*"
	cp -r extensions/$*/. "target/ext/$*"
	cp -r extensions/common/. "target/ext/$*"
	$(DD) if=/dev/zero of=$@ bs=1M count=$$(( ( $$(du -sb "target/ext/$*" | awk '{print $$1}') + 2048 ) / 1024 ))
	$(MKE2FS) -t ext4 -d "target/ext/$*" $@
	rm -rf "target/ext/$*"

$(DEV_IMAGE_FILE): target/rootfs/$(DEV_BASE)
	@if [ -f $(DEV_IMAGE_FILE) ]; then echo "$(DEV_IMAGE_FILE) already exists! Refusing to overwrite"; exit 1; fi
	rm -f target/rootfs/.dev.qcow2
	$(QEMU_IMG) create -f qcow2 -b $(DEV_BASE) -F qcow2 target/rootfs/.dev.qcow2
	mv target/rootfs/.dev.qcow2 $(DEV_IMAGE_FILE)

.PHONY: bootstrap
bootstrap: $(BOOTSTRAP_IMAGE_FILE)
$(BOOTSTRAP_IMAGE_FILE): target/seed
	@if [ -f $(BOOTSTRAP_IMAGE_FILE) ]; then echo "$(BOOTSTRAP_IMAGE) already exists! Refusing to overwrite"; exit 1; fi
	rm -f target/.bootstrap-init.qcow2 target/.bootstrap-external.qcow2
	$(QEMU_IMG) convert -O qcow2 target/seed/init.img target/.bootstrap-init.qcow2
	$(QEMU_IMG) convert -O qcow2 target/seed/external.img target/.bootstrap-external.qcow2
	$(QEMU) $(QEMU_OPTS) -M kernel-irqchip=split -no-reboot -drive file=target/.bootstrap-init.qcow2,format=qcow2 -drive file=target/.bootstrap-external.qcow2,format=qcow2
	rm target/.bootstrap-init.qcow2
	mkdir -p target/rootfs
	mv target/.bootstrap-external.qcow2 $(BOOTSTRAP_IMAGE_FILE)

ifdef BOOTSTRAP_ARGS
.PHONY: target/seed
endif
target/seed: distfiles
	mkdir -p target
	rm -rf target/seed
	./rootfs.py --bare-metal --target target/seed --external-sources --target-size $(IMAGE_SIZE) $(BOOTSTRAP_ARGS)
	rm -rf target/seed/init target/seed/external

distfiles:
	mkdir -p distfiles
	bash mirror.sh distfiles
	bash download-distfiles.sh

# Cleanup

.PHONY: clean
clean:
	rm -rf target/rootfs/.dev

.PHONY: full-clean
full-clean:
	rm -rf distfiles mirrorstate target
