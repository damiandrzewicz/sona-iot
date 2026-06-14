# sona-iot

STM32 firmware workspace bootstrap for modm-based development.

This repository is structured for multiple STM32 firmware targets sharing one
reproducible development environment:

```text
.
├── .devcontainer/          VS Code development container layer
├── app/                    One firmware application per board/target
├── docker/base/            Reusable STM32 + modm toolchain image
├── ext/                    Upstream dependencies, including modm
└── scripts/                Bootstrap helpers
```

## Dependency Policy

- `modm` lives at `ext/modm` as a Git submodule.
- Application code stays outside the modm checkout.
- Generated files from `lbuild build` are intended to be committed.
- Build artifacts are ignored, generated sources are not.

## Bootstrap Flow

1. Clone the repository and initialize the checked-in submodules:

	```sh
	git submodule update --init --recursive
	```

   `ext/modm` is already tracked in [.gitmodules](/workspaces/sona-iot/.gitmodules), so a fresh clone only needs `git submodule update --init --recursive`.

2. Build the reusable STM32 toolchain image before opening the devcontainer:

	```sh
	./scripts/build-devcontainer-base.sh
	```

3. Reopen the repository in the devcontainer.

   The devcontainer does not build [docker/base/Dockerfile](docker/base/Dockerfile)
   on its own. It builds only the thin layer in [.devcontainer/Dockerfile](.devcontainer/Dockerfile),
   which starts from the prebuilt `sona-stm32-base:0.1.0` image tag.

   On first container creation, [.devcontainer/devcontainer.json](/workspaces/sona-iot/.devcontainer/devcontainer.json) runs `./scripts/bootstrap.sh` as its `postCreateCommand`, which initializes submodules inside the container.

4. Inside the container, pick an app folder and generate its modm files:

	```sh
	cd app/smoke-nucleo-f446re
	lbuild build
	cmake --preset debug-arm-none-eabi-gcc
	cmake --build --preset debug-arm-none-eabi-gcc
	```

   The same workflow applies to `app/smoke-nucleo-f401re`.

## VS Code Workspace Layout

- Open the repository root in the devcontainer, not an individual app folder.
- Shared workspace settings, launch configs, extension recommendations, and tasks live in the root [.vscode/settings.json](.vscode/settings.json), [.vscode/launch.json](.vscode/launch.json), [.vscode/extensions.json](.vscode/extensions.json), and [.vscode/tasks.json](.vscode/tasks.json).
- App-local `.vscode` folders are intentionally not tracked.
- The root workspace uses CMake Tools presets and Cortex-Debug instead of app-local debug config.

### CMake Workflow

Each app is configured as a CMake project with checked-in presets and a
checked-in ARM GCC toolchain file:

- [app/smoke-nucleo-f446re/CMakePresets.json](app/smoke-nucleo-f446re/CMakePresets.json)
- [app/smoke-nucleo-f446re/cmake/toolchains/arm-none-eabi-gcc.cmake](app/smoke-nucleo-f446re/cmake/toolchains/arm-none-eabi-gcc.cmake)
- [app/smoke-nucleo-f401re/CMakePresets.json](app/smoke-nucleo-f401re/CMakePresets.json)
- [app/smoke-nucleo-f401re/cmake/toolchains/arm-none-eabi-gcc.cmake](app/smoke-nucleo-f401re/cmake/toolchains/arm-none-eabi-gcc.cmake)

The selected configure preset is the source of truth for:

- target build type such as `Debug` or `Release`
- selected toolchain file
- selected compiler family
- build directory under `app/<target>/out/build/<preset>`

The root workspace currently registers these app roots in [.vscode/settings.json](/workspaces/sona-iot/.vscode/settings.json):

- `app/smoke-nucleo-f446re`
- `app/smoke-nucleo-f401re`

Typical flow inside VS Code:

1. Run `CMake: Select Launch Target` and choose the executable target you want to work on.
2. Run `CMake: Select Configure Preset` and choose a preset such as `Debug | arm-none-eabi-gcc` for that target.
3. The root `.vscode` tasks and debug configurations derive the owning app from the selected launch target directory.
4. Optionally run `CMake: Select Build Target` if you want a build target different from the launch target.
5. Use one of:
	 - `modm: Regenerate project files`
	 - `cmake: Configure selected preset`
	 - `cmake: Build selected launch target`
	 - `cmake: Build selected target`
	 - `cmake: Flash selected target`
	 - `cmake: Clean selected preset`
	 - `cmake: Show current selection`

`cmake: Show current selection` prints the app derived from the selected
launch target together with the configure preset, build target, launch target,
compiler, toolchain file, and launch target directory.

### Debugging and Flashing

The root launch configurations in [.vscode/launch.json](.vscode/launch.json)
use Cortex-Debug together with the executable selected in CMake Tools.

- `Debug selected CMake target` builds the selected launch target and starts debugging.
- `Flash and Debug selected CMake target` flashes via the generated `program` target first, then starts debugging.

The OpenOCD configuration comes from the generated app-local
`<active app>/modm/openocd.cfg`, while the selected executable path comes from
CMake Tools.

#### Linux USB Probe Access

For in-container flashing and debugging on Linux hosts, both the host and the
devcontainer must expose the ST-Link USB device correctly:

- The devcontainer binds `/dev/bus/usb` and allows USB character devices with
	major `189` through `--device-cgroup-rule=c 189:* rmw` in
	[.devcontainer/devcontainer.json](/workspaces/sona-iot/.devcontainer/devcontainer.json).
- The host must assign usable permissions to the ST-Link USB node with a udev
	rule. A working example for ST-Link/V2.1 (`0483:374b`) is:

	```sh
	sudo tee /etc/udev/rules.d/49-stlink.rules >/dev/null <<'EOF'
	SUBSYSTEM=="usb", ATTR{idVendor}=="0483", ATTR{idProduct}=="374b", MODE="0660", GROUP="plugdev", TAG+="uaccess"
	EOF
	sudo groupadd -f plugdev
	sudo usermod -aG plugdev "$USER"
	sudo udevadm control --reload-rules
	sudo udevadm trigger
	```

- After changing host udev rules, unplug and reconnect the board.
- After changing devcontainer mounts or `runArgs`, rebuild the devcontainer.

Useful checks inside the container:

	```sh
	lsusb | grep 0483:374b
	ls -l /dev/bus/usb/*/* | grep plugdev
	openocd -f app/smoke-nucleo-f446re/modm/openocd.cfg -c shutdown
	```

Typical failure modes:

- `LIBUSB_ERROR_NO_DEVICE`: `/dev/bus/usb` is not mounted into the container.
- `LIBUSB_ERROR_ACCESS`: the host udev rule did not grant access to the ST-Link node.
- `LIBUSB_ERROR_IO`: the USB node is visible, but Docker still lacks device-cgroup access.

#### Serial Logging Over ST-Link VCP

The sample apps route `MODM_LOG_INFO` and the other modm logger streams to the
ST-Link virtual COM port at `115200` baud. For the Nucleo sample boards this
appears on the host as a CDC ACM device such as `/dev/ttyACM0`.

Important scope boundary:

- Flashing and debugging run in the devcontainer through `/dev/bus/usb`.
- Serial logging is usually read on the host from `/dev/ttyACM*`.
- If you want to read logs inside the devcontainer, you must pass the TTY device
	through separately.

Typical host-side checks:

	```sh
	dmesg | tail -n 20
	ls /dev/ttyACM* /dev/ttyUSB*
	ls -l /dev/ttyACM0
	```

When the board enumerates correctly, Linux usually reports a line like:

	```text
	cdc_acm ... ttyACM0: USB ACM device
	```

If opening `/dev/ttyACM0` only works with `sudo`, add your user to the host
`dialout` group:

	```sh
	sudo usermod -aG dialout "$USER"
	```

Then start a fresh host login session, or refresh the current shell with:

	```sh
	newgrp dialout
	```

Useful host-side readers:

- `tio /dev/ttyACM0 -b 115200`
- `screen /dev/ttyACM0 115200`
- `stty -F /dev/ttyACM0 115200 raw -echo && cat /dev/ttyACM0`

Notes:

- `screen` exits immediately if the current user cannot open the TTY.
- `tio` uses `Ctrl-t`, then `q` to quit.
- The modm logger writes `\n` line endings. If your terminal renders output as a
	stair-step instead of left-aligned lines, enable line-ending translation in the
	terminal or use a reader that handles LF-only output cleanly.

### Compile Commands

- `compile_commands.json` at the repo root is managed directly by CMake Tools.
- When you configure an app, CMake Tools copies that app's generated
	`compile_commands.json` to the repo root.
- Root VS Code settings point IntelliSense at that file.
- The root workspace uses the CMake Tools configuration provider, so compiler
	flags and include paths follow the currently selected preset.

## Sample Application

`app/smoke-nucleo-f446re` and `app/smoke-nucleo-f401re` are smoke-test targets
used to validate the bootstrap and multi-app workflow. They are not an
architectural commitment for the repo. Additional STM32 targets should be added
as separate folders under `app/`.

## Adding Another Board

1. Copy `app/smoke-nucleo-f446re` to a new `app/<target-name>` folder.
2. Change `<extends>` or `modm:target` in `project.xml`.
3. Update `main.cpp`, `CMakeLists.txt`, and any board-specific configuration.
4. Adjust `CMakePresets.json` or the toolchain file only if the new board needs a different compiler or build layout.
5. Run `lbuild build`, then `cmake --preset debug-arm-none-eabi-gcc`, then `cmake --build --preset debug-arm-none-eabi-gcc` inside that folder.
6. Add the new app path to `cmake.sourceDirectory` in [.vscode/settings.json](/workspaces/sona-iot/.vscode/settings.json) so CMake Tools can discover it from the root workspace.

## Container Scope

The container stack guarantees reproducible code generation and compilation.
Flashing and on-target debugging can also be done in-container, but USB probe
passthrough depends on host Docker permissions and team preference. The current
bootstrap keeps that optional rather than mandatory.

The base image intentionally excludes optional GUI-style debugger frontends such
as `gdbgui` to keep the Python environment stable on top of Ubuntu 24.04.
