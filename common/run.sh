#!/bin/sh

# Securely run an AI tool container:
# - mount working directory as /workspace
# - drop capabilities not required for container operation
# - prevent access to private network ranges
# - use public DNS

set -e

COMMON_DIR="${COMMON_DIR:-$(readlink -f "${SCRIPT_DIR}/../common")}"
. "${COMMON_DIR}/network.sh"

# Resolve instructions path (falling back to common/system.md) and return mount spec.
mount_instructions() {
    rel_path="${1#/}"
    if [ -z "${rel_path}" ]; then
        echo "Error: Relative destination path is required" >&2
        return 1
    fi

    src="$(readlink -f "${HOME}/${rel_path}" 2>/dev/null || true)"
    if [ ! -f "${src}" ]; then
        src="${COMMON_DIR}/system.md"
    fi
    if [ ! -f "${src}" ]; then
        echo "Error: System instructions file not found: ${src}" >&2
        return 1
    fi

    echo "type=bind,src=${src},dst=/home/aiuser/${rel_path},ro,z"
}

# Run containerized AI tool in a hardened sandbox.
run_sandbox() {
    for arg in "$@"; do
        if [ "${arg}" = "-y" ] || [ "${arg}" = "--yolo" ]; then
            echo "Avoid -y/--yolo. It causes unpredictable issues and compromises data integrity. Stick to verified, curated output." >&2
            exit 1
        fi
    done

    ensure_ai_network

    # Extract git author/committer details from host environment, git config, or user identity.
    GIT_AUTHOR_NAME="${GIT_AUTHOR_NAME:-$(git config user.name 2>/dev/null || true)}"
    GIT_AUTHOR_NAME="${GIT_AUTHOR_NAME:-$(id -un)}"
    GIT_AUTHOR_EMAIL="${GIT_AUTHOR_EMAIL:-$(git config user.email 2>/dev/null || true)}"
    GIT_AUTHOR_EMAIL="${GIT_AUTHOR_EMAIL:-$(id -un)@localhost}"
    GIT_COMMITTER_NAME="${GIT_COMMITTER_NAME:-${GIT_AUTHOR_NAME}}"
    GIT_COMMITTER_EMAIL="${GIT_COMMITTER_EMAIL:-${GIT_AUTHOR_EMAIL}}"

    AI_USER_UID=1000
    AI_USER_GID=1000

    # Allocate pseudo-TTY only if both stdin and stdout are interactive terminals.
    RUN_TTY=""
    if [ -t 0 ] && [ -t 1 ]; then
        RUN_TTY="-t"
    fi

    HOST_WORKSPACE="$(readlink -f "${PWD}")"

    # Capability 'dac_override' is required by zypper/rpm.
    # Capabilities 'setuid' and 'setgid' are required by sudo.
    exec podman run \
        -i ${RUN_TTY} \
        --rm \
        -e TERM='xterm-256color' \
        -e COLORTERM='truecolor' \
        -e XDG_CONFIG_HOME='/home/aiuser/.config' \
        -e XDG_DATA_HOME='/home/aiuser/.local/share' \
        -e GIT_AUTHOR_NAME="${GIT_AUTHOR_NAME}" \
        -e GIT_AUTHOR_EMAIL="${GIT_AUTHOR_EMAIL}" \
        -e GIT_COMMITTER_NAME="${GIT_COMMITTER_NAME}" \
        -e GIT_COMMITTER_EMAIL="${GIT_COMMITTER_EMAIL}" \
        --network="${NETWORK}" \
        --cap-drop=all \
        --cap-add=dac_override \
        --cap-add=setgid \
        --cap-add=setuid \
        --userns="keep-id:uid=${AI_USER_UID},gid=${AI_USER_GID}" \
        --tmpfs /tmp \
        --dns=8.8.8.8 \
        --mount "type=bind,src=${HOST_WORKSPACE},dst=/workspace,rw,z" \
        -w "/workspace" \
        "$@"
}
