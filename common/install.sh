#!/bin/sh

set -e

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
ROOT_DIR="$(dirname "${SCRIPT_DIR}")"

usage() {
    cat <<EOF
Usage: $0 [tool]

Install launcher symlinks to ~/bin and system instructions for AI tools.

Arguments:
  tool          Tool to install (e.g. gemini, opencode). Defaults to all tools.

Options:
  -h, --help    Show this help message.
EOF
}

# Safely create or replace a symlink to a file.
link_file() {
    src="$1"
    dest="$2"

    if [ -z "${src}" ] || [ -z "${dest}" ]; then
        echo "Error: Source and destination paths are required" >&2
        exit 1
    fi

    resolved_src="$(readlink -f "${src}")"
    if [ ! -e "${resolved_src}" ]; then
        echo "Error: Source file does not exist: ${src}" >&2
        exit 1
    fi

    if [ -d "${dest}" ] && [ ! -L "${dest}" ]; then
        echo "Error: Destination is an existing directory: ${dest}" >&2
        exit 1
    fi

    mkdir -p "$(dirname "${dest}")"
    rm -f "${dest}"
    ln -s "${resolved_src}" "${dest}"
}

# Install launcher symlink and system instructions for an individual tool.
install_tool() {
    tool="$1"
    tool_dir="${ROOT_DIR}/${tool}"
    if [ "${tool}" = "common" ] || [ ! -d "${tool_dir}" ] || [ ! -f "${tool_dir}/${tool}.sh" ]; then
        echo "Error: Tool launcher script not found: ${tool_dir}/${tool}.sh" >&2
        exit 1
    fi

    case "${tool}" in
        gemini)   dest="${HOME}/.gemini/system.md" ;;
        opencode) dest="${HOME}/.config/opencode/AGENTS.md" ;;
        *)        dest="${HOME}/.${tool}/system.md" ;;
    esac

    chmod +x "${tool_dir}/${tool}.sh"
    link_file "${SCRIPT_DIR}/system.md" "${dest}"
    link_file "${tool_dir}/${tool}.sh" "${HOME}/bin/${tool}"
}

TOOL=""

for arg in "$@"; do
    case "${arg}" in
        -h|--help)
            usage
            exit 0
            ;;
        -*)
            echo "Usage: $0 [tool]" >&2
            exit 2
            ;;
        *)
            if [ -n "${TOOL}" ]; then
                echo "Usage: $0 [tool]" >&2
                exit 2
            fi
            TOOL="${arg}"
            ;;
    esac
done

if [ -z "${TOOL}" ]; then
    echo "No tool specified, installing all tools..."
    for tool_dir in "${ROOT_DIR}"/*/; do
        [ -d "${tool_dir}" ] || continue
        tool="$(basename "${tool_dir}")"
        [ "${tool}" = "common" ] && continue
        if [ -f "${tool_dir}/${tool}.sh" ]; then
            install_tool "${tool}"
        fi
    done
else
    install_tool "${TOOL}"
fi

case ":${PATH}:" in
    *:"${HOME}/bin":*) ;;
    *) echo "Note: ${HOME}/bin is not in PATH. Add it to your ~/.profile or ~/.bashrc." >&2 ;;
esac
