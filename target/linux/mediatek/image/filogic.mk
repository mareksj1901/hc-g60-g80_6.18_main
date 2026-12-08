DTS_DIR := $(DTS_DIR)/mediatek
DEVICE_VARS += SUPPORTED_TELTONIKA_DEVICES
DEVICE_VARS += SUPPORTED_TELTONIKA_HW_MODS

define Image/Prepare
	# For UBI we want only one extra block
	rm -f $(KDIR)/ubi_mark
	echo -ne '\xde\xad\xc0\xde' > $(KDIR)/ubi_mark
endef

define Build/mt7981-bl2
	cat $(STAGING_DIR_IMAGE)/mt7981-$1-bl2.img >> $@
endef

define Build/mt7981-bl31-uboot
	cat $(STAGING_DIR_IMAGE)/mt7981_$1-u-boot.fip >> $@
endef

define Build/simplefit
	cp $@ $@.tmp 2>/dev/null || true
	ptgen -g -o $@.tmp -a 1 -l 1024 \
	-t 0x2e -N FIT		-p $(CONFIG_TARGET_ROOTFS_PARTSIZE)M@17k
	cat $@.tmp >> $@
	rm $@.tmp
endef

define Device/huastlink_hc-common
  DEVICE_VENDOR := Huastlink
  DEVICE_DTS_DIR := ../dts
  DEVICE_PACKAGES := kmod-mt7915e kmod-mt7981-firmware mt7981-wo-firmware \
	kmod-hwmon-gpiofan kmod-usb3 kmod-usb-net-qmi-wwan \
	kmod-usb-net-cdc-mbim kmod-usb-serial-option
  UBINIZE_OPTS := -E 5
  BLOCKSIZE := 128k
  PAGESIZE := 2048
  KERNEL_IN_UBI := 1
endef

define Device/huastlink_hc-stock
  $(call Device/huastlink_hc-common)
  IMAGES += factory.bin
  IMAGE/factory.bin := append-ubi | check-size $$$$(IMAGE_SIZE)
  IMAGE/sysupgrade.bin := sysupgrade-tar | append-metadata
endef

define Device/huastlink_hc-ubootmod
  $(call Device/huastlink_hc-common)
  UBOOTENV_IN_UBI := 1
  IMAGES := sysupgrade.itb
  KERNEL_INITRAMFS_SUFFIX := -recovery.itb
  KERNEL := kernel-bin | gzip
  ARTIFACTS := preloader.bin bl31-uboot.fip
  ARTIFACT/preloader.bin := mt7981-bl2 spim-nand-ddr3
endef

define Device/huastlink_hc-g60
  $(call Device/huastlink_hc-stock)
  DEVICE_MODEL := HC-G60
  DEVICE_DTS := mt7981b-huastlink-hc-g60
  IMAGE_SIZE := 240128k
endef
TARGET_DEVICES += huastlink_hc-g60

define Device/huastlink_hc-g60-ubootmod
  $(call Device/huastlink_hc-ubootmod)
  DEVICE_MODEL := HC-G60 (OpenWrt U-Boot layout)
  DEVICE_DTS := mt7981b-huastlink-hc-g60-ubootmod
  KERNEL_INITRAMFS := kernel-bin | lzma | \
	fit lzma $$(KDIR)/image-$$(firstword $$(DEVICE_DTS)).dtb with-initrd | pad-to 64k
  IMAGE/sysupgrade.itb := append-kernel | \
	fit gzip $$(KDIR)/image-$$(firstword $$(DEVICE_DTS)).dtb external-static-with-rootfs | append-metadata
  ARTIFACT/bl31-uboot.fip := mt7981-bl31-uboot huastlink_hc-g60
endef
TARGET_DEVICES += huastlink_hc-g60-ubootmod

define Device/huastlink_hc-g80
  $(call Device/huastlink_hc-stock)
  DEVICE_MODEL := HC-G80
  DEVICE_DTS := mt7981b-huastlink-hc-g80
  IMAGE_SIZE := 117248k
endef
TARGET_DEVICES += huastlink_hc-g80

define Device/huastlink_hc-g80-ubootmod
  $(call Device/huastlink_hc-ubootmod)
  DEVICE_MODEL := HC-G80 (OpenWrt U-Boot layout)
  DEVICE_DTS := mt7981b-huastlink-hc-g80-ubootmod
  KERNEL_INITRAMFS := kernel-bin | lzma | \
	fit lzma $$(KDIR)/image-$$(firstword $$(DEVICE_DTS)).dtb with-initrd | pad-to 64k
  IMAGE/sysupgrade.itb := append-kernel | \
	fit gzip $$(KDIR)/image-$$(firstword $$(DEVICE_DTS)).dtb external-static-with-rootfs | append-metadata
  ARTIFACT/bl31-uboot.fip := mt7981-bl31-uboot huastlink_hc-g80
  SUPPORTED_DEVICES += mt7981,maxis,hcg80
endef
TARGET_DEVICES += huastlink_hc-g80-ubootmod
