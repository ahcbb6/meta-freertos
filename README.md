# meta-freertos
FreeRTOS distro layer compatible with OpenEmbedded

Currently supported BSPs:
- QEMUARM (OE-Core `qemuarm`, Cortex-A15 on `virt`, single core)
- QEMUARM64 (OE-Core `qemuarm64`, Cortex-A57 on `virt`, single core)
- QEMURISCV32 (OE-Core `qemuriscv32`, RV32GC on `virt`, single hart, machine mode)
- QEMURISCV64 (OE-Core `qemuriscv64`, RV64GC on `virt`, single hart, machine mode)
- QEMUX86 (OE-Core `qemux86`, IvyBridge on Q35, single core, 32-bit protected mode)
- STM32F446 (ST Nucleo board)
- Raspberry Pi Pico (via the [meta-raspberrypi-baremetal](https://github.com/ahcbb6/meta-raspberrypi-baremetal) layer)

For building instructions for the Raspberry Pi Pico, refer to the
[meta-raspberrypi-baremetal layer documentation](https://github.com/ahcbb6/meta-raspberrypi-baremetal/blob/master/README.md).

## Build Status

| master  | [![Build Status][masterbadge]][masterpipeline]   |


[masterbadge]: https://github.com/ahcbb6/meta-freertos/actions/workflows/freertos.yml/badge.svg?branch=master
[masterpipeline]: https://github.com/ahcbb6/meta-freertos/actions/workflows/freertos.yml?query=branch%3Amaster


## Dependencies

This layer depends on:

     URI: https://git.openembedded.org/bitbake
     branch: master

     URI: https://git.openembedded.org/openembedded-core
     branch: master



## License
This layer has an MIT license (see [LICENSE](LICENSE)). The QEMU demo fetches
[FreeRTOS-Kernel](https://github.com/FreeRTOS/FreeRTOS-Kernel),
[FreeRTOS-Demo-OE-BSP](https://github.com/ahcbb6/FreeRTOS-Demo-OE-BSP), and
[FreeRTOS-Demo-OE](https://github.com/ahcbb6/FreeRTOS-Demo-OE), each with
its own license.


## FreeRTOS build setup

1.- Clone the required repositories
```bash
$ git clone https://git.openembedded.org/bitbake
$ git clone https://git.openembedded.org/openembedded-core
$ git clone https://github.com/ahcbb6/meta-freertos.git
```
2.- Add meta-freertos to your bblayers.conf
```bash
$ source openembedded-core/oe-init-build-env
$ bitbake-layers add-layer meta-freertos
```
3.- Add the required variables to your local.conf
```bash
$ echo "DISTRO = \"freertos\"" >> ./conf/local.conf
# If building for QEMU ARMv7 use:
$ echo "MACHINE = \"qemuarm\"" >> ./conf/local.conf
# If, instead, building for QEMU AArch64 use:
$ echo "MACHINE = \"qemuarm64\"" >> ./conf/local.conf
# If, instead, building for QEMU RISC-V 64-bit use:
$ echo "MACHINE = \"qemuriscv64\"" >> ./conf/local.conf
# If, instead, building for QEMU RISC-V 32-bit use:
$ echo "MACHINE = \"qemuriscv32\"" >> ./conf/local.conf
# If, instead, building for QEMU x86 32-bit use:
$ echo "MACHINE = \"qemux86\"" >> ./conf/local.conf
# If, instead, building for STM32 use:
$ echo "MACHINE = \"stm32f446\"" >> ./conf/local.conf
```

## Build a FreeRTOS demo as a standalone application:
4.- Build a sample FreeRTOS standalone application:
```bash
# For QEMU:
$ bitbake freertos-demo
# For STM32:
$ bitbake freertos-demo-stm32
```
5.- Run the application on QEMU (or flash the .hex file on the deploy directory for STM32):
```bash
$ runqemu nographic
```

After running runqemu you should be able to see the output of the application on QEMU and interact with it.

The `qemuarm` and `qemuarm64` demos share application tasks, QEMU `virt`
UART/GICv2 drivers, timer scheduling, configuration, and linker layout.
Only startup, exception vectors, register access, and the upstream kernel port
differ: `ARM_CA9` for Cortex-A15 and `ARM_AARCH64` at EL1 for Cortex-A57.

The ARM demos use the architectural physical timer and PL011 console.
`qemuriscv32` and `qemuriscv64` run the same application with the upstream
`RISC-V` kernel port, a 16550-compatible UART, and the CLINT `mtime`/`mtimecmp`
timer. Both boot
directly in machine mode without OpenSBI or U-Boot; the BSP supplies startup,
memory layout, and fatal trap diagnostics. Yocto's RV32GC/ILP32D and
RV64GC/LP64D tunes are retained,
with floating-point context handling enabled in the upstream port.


`qemux86` uses the upstream `IA32_flat` port, Multiboot ELF startup, flat
32-bit segments, a polled COM1 console, and the local APIC timer calibrated
against the PIT. The distro disables floating-point/SIMD code generation for
the application and target runtime libraries because this configuration saves
integer task contexts only.


The demo echoes printable ASCII as it is typed, it also prints `Task1` every two seconds
using `vTaskDelay` and `Periodic task 10 secs` every ten seconds using
`xTaskDelayUntil`.

All five QEMU machines use the same `freertos-demo` target and publish ELF, binary, and
QEMU boot configuration artifacts in CI. All QEMU boot configurations select
the ELF image so QEMU uses its linked entry point.


The application is fetched from
[FreeRTOS-Demo-OE](https://github.com/ahcbb6/FreeRTOS-Demo-OE).
The reusable classes separate shared build integration from machine settings:

- [freertos-qemubsp](classes/freertos-qemubsp.bbclass) fetches
  [FreeRTOS-Demo-OE-BSP](https://github.com/ahcbb6/FreeRTOS-Demo-OE-BSP),
  passes source paths and compiler settings, and configures single-core ELF
  booting without a root filesystem. It inherits `freertos-image`, which
  fetches the upstream kernel separately.
- [freertos-qemuvirt](classes/freertos-qemuvirt.bbclass) inherits the shared
  class and supplies ARM/RISC-V `virt` machine settings and ARM port flags
  and compatibility patches.
- [freertos-qemux86](classes/freertos-qemux86.bbclass) inherits the shared
  class and supplies the Q35/IvyBridge machine, COM1 console, and non-KVM
  runtime-test settings for `qemux86`.

The demo recipe selects `freertos-qemux86` for `qemux86`, otherwise
`freertos-qemuvirt`. Other applications can inherit the appropriate
machine-specific class to reuse the BSP.


To run the echo and periodic-output runtime tests, add these settings to
`local.conf` and run `bitbake freertos-demo -c testimage`:
```bitbake
IMAGE_CLASSES += "testimage"
IMAGE_FEATURES += "allow-empty-password empty-root-password allow-root-login"
TEST_SUITES = "freertos_echo freertos_periodic"
```


Sample output on any supported QEMU machine:
```bash
FreeRTOS V11.3.3 on QEMU virt
Waiting For Notification - Blocked...
~
You entered: "~"
Unblocked
Waiting For Notification - Blocked...
Task1
Periodic task 10 secs
```


## Build Linux along with FreeRTOS (Linux on qemuarm64 and FreeRTOS on qemuarm):
(First 3 steps still apply)

4.- Enable multiconfig builds on your local.conf
```bash
$ echo "BBMULTICONFIG = \"dummy-arm64\"" >> ./conf/local.conf
$ echo "MACHINE = \"qemuarm\"" >> ./conf/local.conf
```
5.- Create a multiconfig dependency so freertos gets built automatically when building Linux
```bash
$ echo "do_image[mcdepends] = \"mc:dummy-arm64::freertos-demo:do_image\"" >> ./conf/local.conf
```
6.- Build Linux image and get a FreeRTOS demo for free!
```bash
$ bitbake mc:dummy-arm64:core-image-minimal
```
7.- Run the FreeRTOS application on QEMU:
```bash
$ runqemu nographic
```
8.- Run the Linux image on QEMU (Assuming you used the default settings):
```bash
$ runqemu nographic tmp-qemuarm64-glibc/deploy/images/qemuarm64/core-image-minimal-qemuarm64.qemuboot.conf
```
