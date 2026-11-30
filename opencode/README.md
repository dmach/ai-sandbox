## HOWTO

- run `./install.sh` to symlink `opencode.sh` to `~/bin/opencode`
- run `./build.sh` to build the shared base and `opencode` container images; use
  `./build.sh --reuse-base-image` (or `./build.sh -r`) to reuse an existing
  base image
- run `opencode` from any directory you want to work with
- on first use, run `/connect` in OpenCode to configure a provider

OpenCode's user configuration and data are persisted in `~/.config/opencode`
and `~/.local/share/opencode`. The current working directory is mounted at
`/workspace` inside the container.

## HOW IT WORKS

- see `opencode.sh` for container details
- shared container dependencies and network setup are in `../common/`
