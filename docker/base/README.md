# STM32 Base Image

This image is the reusable toolchain layer for all STM32 firmware in this
repository.

## Contents

- Ubuntu 24.04 base
- Python 3, pip, SCons, CMake, Ninja, build-essential
- xPack GNU Arm Embedded GCC 14.2.1-1.1
- xPack OpenOCD 0.12.0-7
- `lbuild`, `GitPython`, `jinja2`, `pyelftools`
- `gdb-multiarch`, `usbutils`, `udev`, `pkg-config`

## Build

```sh
./scripts/build-devcontainer-base.sh
```

The resulting `sona-stm32-base:0.1.0` image is then consumed by
[.devcontainer/Dockerfile](.devcontainer/Dockerfile) via `FROM ${BASE_IMAGE}`.

## Versioning

- Update `ARM_GCC_VERSION` only when the team agrees to a toolchain bump.
- Update `OPENOCD_VERSION` only when there is a debugger or target support need.
- Retag the image when tool versions change so the devcontainer remains
  reproducible.
