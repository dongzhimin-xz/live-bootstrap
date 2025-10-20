SHELL := $(shell which bash)
export PATH := $(PATH):/usr/sbin
comma = ,

QEMU ?= qemu-system-x86_64
QEMU_IMG ?= qemu-img
MKE2FS ?= mke2fs
DD ?= dd

BOOTSTRAP_IMAGE ?= live-bootstrap.qcow2
BOOTSTRAP_IMAGE_FILE := target/rootfs/$(BOOTSTRAP_IMAGE)
BOOTSTRAP_PLATFORM ?= bare-metal
BOOTSTRAP_IMAGE_SIZE ?= 256G
BOOTSTRAP_OFFLINE ?=
EXTRA_BOOTSTRAP_ARGS ?=
BOOTSTRAP_EXTS ?=

QEMU_CPU ?= host
QEMU_RAM ?= 16384
QEMU_CORES ?= 12
QEMU_PORT_SPICE ?= 5999

QEMU_PORT_SSH ?= 5922
ifeq ($(BOOTSTRAP_PLATFORM),qemu)
	QEMU_SERIAL ?= -nographic
	QEMU_DISPLAY ?= -spice addr=0.0.0.0,port=$(QEMU_PORT_SPICE),disable-ticketing=on
else
	QEMU_SERIAL ?= -serial vc
	QEMU_DISPLAY ?= -display curses -spice addr=0.0.0.0,port=$(QEMU_PORT_SPICE),disable-ticketing=on
endif
ifdef BOOTSTRAP_OFFLINE
	QEMU_NIC ?= -nic none
else
	QEMU_NIC ?= -nic user,model=e1000,hostfwd=tcp::$(QEMU_PORT_SSH)-:22
endif
QEMU_OPTS_EXTRA ?=
QEMU_OPTS ?= -enable-kvm -m $(QEMU_RAM)M -smp $(QEMU_CORES) -cpu $(QEMU_CPU) $(QEMU_NIC) $(QEMU_SERIAL) $(QEMU_DISPLAY) $(QEMU_OPTS_EXTRA)


# Calculate swap size based on available RAM and cores
# Being on 32 bit allows the system to use 4GiB of RAM at most (unless the CPU and kernel support PAE).
RAM_AVAILABLE := $(shell if (( $(QEMU_RAM) > 4096 )); then echo 4096; else echo $(QEMU_RAM); fi)
# Calculate the SWAP_SIZE so that there are at least 512MiB of memory available per core
RAM_WANTED := $(shell echo $$(($(QEMU_CORES) * 512)))
SWAP_SIZE := $(shell echo $$(($(RAM_WANTED) - $(RAM_AVAILABLE))))
BOOTSTRAP_SWAP_ARG := $(shell if (( $(SWAP_SIZE) > 0 )); then echo "--swap $(SWAP_SIZE)"; else echo ""; fi)

DEV_SUFFIX ?=
DEV_BASE ?= $(BOOTSTRAP_IMAGE)
DEV_IMAGE_FILE := target/rootfs/dev$(if $(DEV_SUFFIX),-$(DEV_SUFFIX),).qcow2
MOUNT_EXT ?=


boot-dev: $(DEV_IMAGE_FILE) $(if $(MOUNT_EXT),target/ext/$(MOUNT_EXT).img,)
	$(QEMU) $(QEMU_OPTS) \
		-drive file=$(DEV_IMAGE_FILE),format=qcow2 \
		$(if $(MOUNT_EXT),-drive file=target/ext/$(MOUNT_EXT).img$(comma)format=raw,) \

target/ext/%.img: extensions/%/distfiles $(shell find extensions/common extensions/$* -type f)
	mkdir -p "target/ext/$*"
	cp -r --dereference extensions/$*/. "target/ext/$*"
	cp -r --dereference extensions/common/. "target/ext/$*"
	size=$$(( $$(du -sb "target/ext/$*" | awk '{print $$1}') / 1024 / 1024 * 125 / 100 )) && \
		size=$$(( size > 1 ? size : 1 )) && \
		$(DD) if=/dev/zero of=$@ bs=1M count=$$size
	# Use ext2 to save space on the journal which we don't need here anyway
	$(MKE2FS) -t ext2 -d "target/ext/$*" $@
	rm -rf "target/ext/$*"

.PRECIOUS: extensions/%/distfiles # Otherwise make tries to delete them after building the image
extensions/%/distfiles:
	cd extensions/$* && bash ../../download-distfiles.sh

.PRECIOUS: $(DEV_IMAGE_FILE)
$(DEV_IMAGE_FILE): target/rootfs/$(DEV_BASE)
	@if [ -f $(DEV_IMAGE_FILE) ]; then echo "$(DEV_IMAGE_FILE) already exists! Refusing to overwrite"; exit 1; fi
	rm -f target/rootfs/.dev.qcow2
	$(QEMU_IMG) create -f qcow2 -b $(DEV_BASE) -F qcow2 target/rootfs/.dev.qcow2
	mv target/rootfs/.dev.qcow2 $(DEV_IMAGE_FILE)

.PHONY: bootstrap
bootstrap: $(BOOTSTRAP_IMAGE_FILE)

.PRECIOUS: $(BOOTSTRAP_IMAGE_FILE)
$(BOOTSTRAP_IMAGE_FILE): target/seed
	@if [ -f $(BOOTSTRAP_IMAGE_FILE) ]; then echo "$(BOOTSTRAP_IMAGE) already exists! Refusing to overwrite"; exit 1; fi
	rm -f target/.bootstrap-init.qcow2 target/.bootstrap-external.qcow2
	$(QEMU_IMG) convert -O qcow2 target/seed/init.img target/.bootstrap-init.qcow2
	$(QEMU_IMG) convert -O qcow2 target/seed/external.img target/.bootstrap-external.qcow2
	$(QEMU_IMG) resize target/.bootstrap-external.qcow2 $(BOOTSTRAP_IMAGE_SIZE)
	$(QEMU) $(QEMU_OPTS) -M kernel-irqchip=split -no-reboot -drive file=target/.bootstrap-init.qcow2,format=qcow2 -drive file=target/.bootstrap-external.qcow2,format=qcow2
	rm target/.bootstrap-init.qcow2
	mkdir -p target/rootfs
	mv target/.bootstrap-external.qcow2 $(BOOTSTRAP_IMAGE_FILE)

target/seed: distfiles $(foreach ext,$(BOOTSTRAP_EXTS),extensions/$(ext)/distfiles)
	mkdir -p target
	rm -rf target/seed
	./rootfs.py --${BOOTSTRAP_PLATFORM} --target target/seed --external-sources --target-size $(BOOTSTRAP_IMAGE_SIZE) $(BOOTSTRAP_SWAP_ARG) $(foreach ext,$(BOOTSTRAP_EXTS),--extension $(ext)) $(if $(BOOTSTRAP_OFFLINE),--offline) $(EXTRA_BOOTSTRAP_ARGS)
	rm -rf target/seed/init target/seed/external

.PRECIOUS: distfiles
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
