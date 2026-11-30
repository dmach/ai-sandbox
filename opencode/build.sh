#!/bin/sh

set -e

REUSE_BASE_IMAGE=0
for arg in "$@"; do
    case "$arg" in
        -r|--reuse-base-image) REUSE_BASE_IMAGE=1 ;;
        *)
            echo "Usage: $0 [-r|--reuse-base-image]" >&2
            exit 2
            ;;
    esac
done

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"

if [ "$REUSE_BASE_IMAGE" -eq 0 ]; then
    "${SCRIPT_DIR}/../common/build.sh"
fi

podman build --no-cache -t opencode "$SCRIPT_DIR"
