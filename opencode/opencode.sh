#!/bin/sh

set -e

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
. "${SCRIPT_DIR}/../common/run.sh"

mkdir -p "${HOME}/.config/opencode" "${HOME}/.local/share/opencode"

run_sandbox \
    --mount "type=bind,src=${HOME}/.config/opencode,dst=/home/aiuser/.config/opencode,rw,z" \
    --mount "$(mount_instructions .config/opencode/AGENTS.md)" \
    --mount "type=bind,src=${HOME}/.local/share/opencode,dst=/home/aiuser/.local/share/opencode,rw,z" \
    opencode \
    opencode "$@"
