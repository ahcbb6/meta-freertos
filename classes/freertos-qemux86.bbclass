# Single-core qemux86 support using the upstream IA32_flat port.

inherit freertos-qemubsp

COMPATIBLE_MACHINE = "^qemux86$"

QB_MACHINE = "-machine q35,i8042=off"
QB_CPU:qemux86 = "-cpu IvyBridge"
QB_CPU_KVM:qemux86 = "-cpu IvyBridge"
QB_KERNEL_CMDLINE_APPEND = ""
SERIAL_CONSOLES = "115200;ttyS0"

# Keep testimage usable without host KVM access, including hosted CI runners.
QEMU_USE_KVM = ""
