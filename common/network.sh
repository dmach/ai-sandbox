#!/bin/sh

ensure_ai_network() {
    NETWORK='ai-isolated-net'
    NETWORK_CONFIG="$HOME/.local/share/containers/storage/networks/${NETWORK}.json"

    podman network exists "${NETWORK}"
    if [ $? -ne 0 ]; then
        podman network create "${NETWORK}" --subnet 172.16.0.0/24 --gateway 172.16.0.1

        echo "$(jq '.routes += [
            {"destination": "10.0.0.0/8", "gateway": "172.16.0.254"},
            {"destination": "192.168.0.0/16", "gateway": "172.16.0.254"}
        ]' "${NETWORK_CONFIG}")" > "${NETWORK_CONFIG}"
    fi
}
