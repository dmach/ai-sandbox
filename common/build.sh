#!/bin/sh

set -e

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
ROOT_DIR="$(dirname "${SCRIPT_DIR}")"

usage() {
    cat <<EOF
Usage: $0 [tool] [-r|--reuse-base-image]

Build container images for AI sandbox tools.

Arguments:
  tool                      Tool to build (e.g. gemini, opencode). Defaults to all tools.
                            Use 'base' to build only the shared base image.

Options:
  -r, --reuse-base-image    Reuse existing localhost/ai-sandbox-base image if present.
  -h, --help                Show this help message.
EOF
}

# Build the shared base image.
build_base() {
    podman build --pull=always --no-cache \
        -t localhost/ai-sandbox-base:latest \
        "${SCRIPT_DIR}"
}

# Build an individual tool container image.
build_tool() {
    tool="$1"
    tool_dir="${ROOT_DIR}/${tool}"
    if [ "${tool}" = "common" ] || [ ! -d "${tool_dir}" ] || [ ! -f "${tool_dir}/Containerfile" ]; then
        echo "Error: Tool directory with Containerfile not found: ${tool_dir}" >&2
        exit 1
    fi

    podman build --no-cache -t "${tool}" "${tool_dir}"
}

TOOL=""
REUSE_BASE_IMAGE=0

for arg in "$@"; do
    case "${arg}" in
        -h|--help)
            usage
            exit 0
            ;;
        -r|--reuse-base-image)
            REUSE_BASE_IMAGE=1
            ;;
        -*)
            echo "Usage: $0 [tool] [-r|--reuse-base-image]" >&2
            exit 2
            ;;
        *)
            if [ -n "${TOOL}" ]; then
                echo "Usage: $0 [tool] [-r|--reuse-base-image]" >&2
                exit 2
            fi
            TOOL="${arg}"
            ;;
    esac
done

BASE_ONLY=0

# Treat 'base' and 'common' as requests to build the common base image.
if [ "${TOOL}" = "base" ] || [ "${TOOL}" = "common" ]; then
    BASE_ONLY=1
    TOOL=""
fi

# Fail fast if specified tool does not exist before building base image.
if [ -n "${TOOL}" ]; then
    tool_dir="${ROOT_DIR}/${TOOL}"
    if [ ! -d "${tool_dir}" ] || [ ! -f "${tool_dir}/Containerfile" ]; then
        echo "Error: Tool directory with Containerfile not found: ${tool_dir}" >&2
        exit 1
    fi
fi

if [ -z "${TOOL}" ] && [ "${BASE_ONLY}" -eq 0 ]; then
    echo "No tool specified, building all tools..."
fi

if [ "${REUSE_BASE_IMAGE}" -eq 0 ] || ! podman image exists localhost/ai-sandbox-base:latest; then
    build_base
fi

if [ "${BASE_ONLY}" -eq 1 ]; then
    exit 0
fi

if [ -z "${TOOL}" ]; then
    for tool_dir in "${ROOT_DIR}"/*/; do
        [ -d "${tool_dir}" ] || continue
        tool="$(basename "${tool_dir}")"
        [ "${tool}" = "common" ] && continue
        if [ -f "${tool_dir}/Containerfile" ]; then
            build_tool "${tool}"
        fi
    done
    exit 0
fi

build_tool "${TOOL}"
