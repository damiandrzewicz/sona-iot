#!/usr/bin/env sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
IMAGE_TAG=${BASE_IMAGE_TAG:-sona-stm32-base:0.1.0}

echo "Building ${IMAGE_TAG} from docker/base/Dockerfile"
exec docker build -t "${IMAGE_TAG}" "$REPO_ROOT/docker/base"