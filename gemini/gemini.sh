#!/bin/sh

set -e

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
. "${SCRIPT_DIR}/../common/run.sh"

mkdir -p "${HOME}/.gemini"

# Note: '--runtime=krun' currently has a bug where pressing 'Enter' does not submit
# prompt input in Gemini CLI, so standard container runtime is used.
run_sandbox \
    -e GEMINI_API_KEY="${GEMINI_API_KEY}" \
    -e GOOGLE_CLOUD_PROJECT="${GOOGLE_CLOUD_PROJECT}" \
    -e GEMINI_SANDBOX='0' \
    -e GEMINI_CLI_TRUST_WORKSPACE='1' \
    -e GEMINI_SYSTEM_MD="/home/aiuser/.gemini/system.md" \
    --mount "type=bind,src=${HOME}/.gemini,dst=/home/aiuser/.gemini,rw,z" \
    --mount "$(mount_instructions .gemini/system.md)" \
    gemini \
    gemini --no-sandbox "$@"
