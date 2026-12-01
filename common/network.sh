#!/bin/sh

set -e

NETWORK="${NETWORK:-ai-isolated-net}"

# Create an isolated network blocking private RFC1918 address ranges.
ensure_ai_network() {
    if ! podman network exists "${NETWORK}"; then
        podman network create "${NETWORK}" \
            --subnet 172.16.0.0/24 \
            --gateway 172.16.0.1 \
            --route 10.0.0.0/8,172.16.0.254 \
            --route 172.16.0.0/12,172.16.0.254 \
            --route 192.168.0.0/16,172.16.0.254
    fi
}
