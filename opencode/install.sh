#!/bin/sh

set -e

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
exec "${SCRIPT_DIR}/../common/install.sh" "$(basename "${SCRIPT_DIR}")" "$@"
