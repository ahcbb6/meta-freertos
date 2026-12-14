# Shared source and build integration for the QEMU BSPs.

inherit freertos-image

PACKAGE_ARCH = "${MACHINE_ARCH}"
FILESEXTRAPATHS:prepend := "${LAYERDIR_meta-freertos}/classes/files:"

FREERTOS_BSP_SRC ?= "${UNPACKDIR}/bsp"
SRC_URI:append = " git://github.com/ahcbb6/FreeRTOS-Demo-OE-BSP.git;name=bsp;destsuffix=bsp;branch=main;protocol=https"
SRCREV_bsp ?= "9fa33333a67f190b9206fa0e3fd2971af928886c"
SRCREV_FORMAT = "freertos_app_bsp"
LIC_FILES_CHKSUM:append = " file://${FREERTOS_BSP_SRC}/LICENSE;md5=84f28cbb4c7940fe70671601f2c750cb"

CFLAGS:append = " -ffreestanding -fno-stack-protector -fno-pie"
EXTRA_OEMAKE += "BSP_SRC='${FREERTOS_BSP_SRC}' ARCH='${TARGET_ARCH}' CC='${CC}' OBJCOPY='${OBJCOPY}' LDFLAGS='${LDFLAGS}'"

QB_SMP = "-smp 1"
QB_DEFAULT_KERNEL = "${IMAGE_LINK_NAME}.elf"
QB_DEFAULT_FSTYPE = "elf"
QB_ROOTFS = "none"
QB_SERIAL_OPT = ""
QB_TCPSERIAL_OPT = ""
