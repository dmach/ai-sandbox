#!/bin/sh

set -e

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
. "${SCRIPT_DIR}/../common/run.sh"

mkdir -p "${HOME}/.config/opencode" "${HOME}/.local/share/opencode"

run_sandbox \
    -v "${HOME}/.config/opencode:/home/aiuser/.config/opencode:rw,z" \
    -v "$(mount_instructions .config/opencode/AGENTS.md)" \
    -v "${HOME}/.local/share/opencode:/home/aiuser/.local/share/opencode:rw,z" \
    opencode \
    opencode "$@"
