#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="pramod-khalkar-dev-tools-test"

command -v docker >/dev/null 2>&1 || {
  printf '✗ Error: Docker is required to open the isolated test shell.\n' >&2
  exit 1
}

docker build --tag "$IMAGE" "$ROOT"
exec docker run --rm --interactive --tty \
  --volume "$ROOT:/workspace" \
  --workdir /workspace \
  "$IMAGE"
