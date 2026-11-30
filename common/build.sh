#!/bin/sh

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"

podman build --pull=always --no-cache \
    -t localhost/ai-sandbox-base:latest \
    "$SCRIPT_DIR"
