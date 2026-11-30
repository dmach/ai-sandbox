#!/bin/sh

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"

mkdir -p ~/bin
ln -sf "$SCRIPT_DIR/opencode.sh" ~/bin/opencode
