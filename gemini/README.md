## HOWTO

- run `./install.sh` to

  - symlink gemini.sh -> ~/bin/gemini
  - symlink system.md -> ~/.gemini/

- run `./build.sh` to build the shared base and `gemini` container images; use
  `./build.sh --reuse-base-image` (or `./build.sh -r`) to reuse an existing
  base image

- run `export GOOGLE_CLOUD_PROJECT=<your project>`

- run `gemini` from any directory you want to work with


## HOW IT WORKS

- see gemini.sh for details
- shared container dependencies and network setup are in `../common/`
