#!/bin/sh

# securely run opencode in a container:
# - mount the working directory as /workspace
# - drop all capabilities that are not required for a good reason
# - prevent from accessing private network ranges
# - use public DNS

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
. "${SCRIPT_DIR}/../common/network.sh"
ensure_ai_network

# extract the git author/email from either local or global git config
GIT_AUTHOR_NAME="$(git config user.name)"
GIT_AUTHOR_EMAIL="$(git config user.email)"

AI_USER_UID=1000
AI_USER_GID=1000

mkdir -p "${HOME}/.config/opencode" "${HOME}/.local/share/opencode"

# capability 'dac_override' is required by zypper/rpm
# capabilities 'setuid' and 'setgid' are required by sudo
podman run \
    -it \
    --rm \
    -e TERM='xterm-256color' \
    -e COLORTERM='truecolor' \
    -e XDG_CONFIG_HOME='/home/aiuser/.config' \
    -e XDG_DATA_HOME='/home/aiuser/.local/share' \
    -e GIT_AUTHOR_NAME="${GIT_AUTHOR_NAME}" \
    -e GIT_AUTHOR_EMAIL="${GIT_AUTHOR_EMAIL}" \
    --network="${NETWORK}" \
    --cap-drop=all \
    --cap-add=dac_override \
    --cap-add=setgid \
    --cap-add=setuid \
    --userns="keep-id:uid=${AI_USER_UID},gid=${AI_USER_GID}" \
    --tmpfs /tmp \
    --dns=8.8.8.8 \
    -v "${HOME}/.config/opencode:/home/aiuser/.config/opencode:rw,z" \
    -v "${HOME}/.local/share/opencode:/home/aiuser/.local/share/opencode:rw,z" \
    -v "${PWD}:/workspace:rw,z" \
    -w "/workspace" \
    opencode \
    opencode "$@"
