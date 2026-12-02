## HOWTO

- Run `./install.sh` to:
  - symlink `gemini.sh` -> `~/bin/gemini`
  - symlink `../common/system.md` -> `~/.gemini/system.md`

- Run `./build.sh` to build the shared base and `gemini` container images (or `./build.sh -r`).

- Run `export GOOGLE_CLOUD_PROJECT=<your project>` (or `export GEMINI_API_KEY=<your key>`).

- Run `gemini` from any directory you want to work with.


## HOW IT WORKS

- See `gemini.sh` for container details.
- Shared container dependencies and network setup are in `../common/`.
