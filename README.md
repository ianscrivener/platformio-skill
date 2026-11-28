# platformio-skill

An AI agent skill for PlatformIO. It helps an agent install the `pio` CLI, write `platformio.ini`, and run build, upload, monitor, test and library commands.

## Contents

- `platformio/SKILL.md` - the skill.
- `platformio/scripts/fetch_docs.sh` - downloads the PlatformIO docs (optional).

## Install

Copy the `platformio/` folder into your skills folder. For Claude Code, use `~/.claude/skills/`:

```bash
cp -r platformio ~/.claude/skills/
```

## PlatformIO CLI

The skill needs the `pio` CLI. If `pio --version` fails, install it. The skill gives the steps. The best method is the installer script:

```bash
curl -fsSL -o get-platformio.py https://raw.githubusercontent.com/platformio/platformio-core-installer/master/get-platformio.py
python3 get-platformio.py
```

See the [official installation guide](https://docs.platformio.org/en/latest/core/installation/index.html).

## Optional: PlatformIO docs as Markdown

The skill does not include the PlatformIO documentation. The documentation has about 1,900 files (15 MB, or 4 MB as a zip).

When the agent needs more detail, it can download the latest docs once:

```bash
bash platformio/scripts/fetch_docs.sh            # download, or reuse the cache
bash platformio/scripts/fetch_docs.sh --refresh  # get a new copy
```

The script puts the files in `~/.cache/platformio-docs-markdown/`. Set `PIO_DOCS_CACHE` to use a different folder.

[platformio-docs-markdown](https://github.com/ianscrivener/platformio-docs-markdown) generates these files from the official documentation. Download the zip from its [releases page](https://github.com/ianscrivener/platformio-docs-markdown/releases).

## License

Apache 2.0. See `LICENSE`.
