## HOWTO

- Run `./install.sh` to:
  - symlink `opencode.sh` -> `~/bin/opencode`
  - symlink `../common/system.md` -> `~/.config/opencode/AGENTS.md`

- Run `./build.sh` to build the shared base and `opencode` container images (or `./build.sh -r`).

- Run `opencode` from any directory you want to work with.

- On first use, run `/connect` in OpenCode to configure a provider.


## HOW IT WORKS

- See `opencode.sh` for container details.
- Shared container dependencies and network setup are in `../common/`.
