#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

if ! git -C ext/modm rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "ext/modm is missing. Add the modm submodule first:" >&2
  echo "  git submodule add https://github.com/modm-io/modm.git ext/modm" >&2
  exit 1
fi

git submodule update --init --recursive

echo "Bootstrap prerequisites are present."
echo "Next steps:"
echo "  Choose an app folder under app/, for example:"
echo "    cd app/smoke-nucleo-f446re"
echo "  Generate modm files:"
echo "    lbuild build"
echo "  Configure and build with CMake:"
echo "    cmake --preset debug-arm-none-eabi-gcc"
echo "    cmake --build --preset debug-arm-none-eabi-gcc"
echo "  In VS Code, select a CMake launch target and use the root .vscode tasks/launch configs."
