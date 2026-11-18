# Shared BSP integration for OE-Core's QEMU virt machines.

inherit freertos-qemubsp

COMPATIBLE_MACHINE = "^(qemuarm|qemuarm64|qemuriscv32|qemuriscv64)$"
SRC_URI:append:qemuarm64 = " file://0001-ARM_AARCH64-include-string.h-for-memset.patch;patchdir=${FREERTOS_SRC_DIR}"

# The IRQ handlers do not preserve FP/SIMD registers unless switching tasks.
CFLAGS:append:qemuarm = " -mgeneral-regs-only"
CFLAGS:append:qemuarm64 = " -mgeneral-regs-only"
CFLAGS:append:qemuarm64 = " -DGUEST"

# ARM ports use GICv2; RISC-V boots directly in machine mode.
QB_MACHINE = "-machine virt,gic-version=2,virtualization=off,secure=off"
QB_MACHINE:append:qemuarm = ",highmem=off"
QB_MACHINE:qemuriscv64 = "-machine virt"
QB_MACHINE:qemuriscv32 = "-machine virt"
QB_CPU:qemuriscv64 = "-cpu rv64"
QB_CPU:qemuriscv32 = "-cpu rv32"
QB_KERNEL_CMDLINE_APPEND:qemuriscv64 = ""
QB_KERNEL_CMDLINE_APPEND:qemuriscv32 = ""
EXTRA_IMAGEDEPENDS:remove:qemuriscv64 = "opensbi u-boot"
EXTRA_IMAGEDEPENDS:remove:qemuriscv32 = "opensbi u-boot"
SERIAL_CONSOLES = "115200;ttyAMA0"
SERIAL_CONSOLES:qemuriscv64 = "115200;ttyS0"
SERIAL_CONSOLES:qemuriscv32 = "115200;ttyS0"
