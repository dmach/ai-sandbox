## Shared container base

Run `./build.sh` in `gemini/` or `opencode/`; each script builds this shared
`ai-sandbox-base` image first, then its tool-specific image.

Run `./build.sh` here to build or update only the common base.

To update both tool images while building the base only once, run from the
repository root:

```sh
./common/build.sh
./gemini/build.sh --reuse-base-image
./opencode/build.sh --reuse-base-image
```

Both tool build scripts also accept `-r` as a short alias.

The shared isolated network setup is in `network.sh`.
