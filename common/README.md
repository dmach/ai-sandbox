## Shared container base

Run `./build.sh` here to build the shared base image and all discovered tool images:

```sh
./common/build.sh
```

Or reuse an existing base image:

```sh
./common/build.sh -r
```

To build only the shared base image:

```sh
./common/build.sh base
```

To build an individual tool, run `./build.sh` in its directory (or `./common/build.sh <tool>`);
each script builds the shared `ai-sandbox-base` image first (unless `-r` is given),
then its tool image:

```sh
./gemini/build.sh
./opencode/build.sh
```

To install all tools at once, run:

```sh
./common/install.sh
```

To install an individual tool, run `./install.sh` in its directory (or `./common/install.sh <tool>`).

The shared container runner is in `run.sh`, build engine in `build.sh`,
isolated network setup in `network.sh`, install helper in `install.sh`,
and shared system instructions in `system.md`.
