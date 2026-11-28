---
name: platformio
description: Help with PlatformIO embedded development. Install the `pio` CLI, write and debug platformio.ini, and run build, upload, monitor, test, check, debug and library commands. Boards include ESP32, ESP8266, Arduino, STM32, RP2040 and Teensy. Use this skill when the user mentions PlatformIO, pio, platformio.ini, "pio run", "pio device monitor", env sections, build_flags, lib_deps, upload_port or board IDs. Also use it when the user wants to build or flash microcontroller firmware outside the Arduino IDE, even if they do not say "PlatformIO".
---

# PlatformIO

PlatformIO Core (`pio`) is a CLI build system and package manager for embedded firmware. A project is a folder with `platformio.ini` and a `src/` folder.

## 1. Check that `pio` is installed

Run `pio --version`. If the command is not found, tell the user to install it. Do not install it without their approval.

Install methods, best first:

1. **Installer script (recommended, macOS/Linux/Windows).** It makes an isolated Python virtual environment and needs no sudo.
   ```bash
   curl -fsSL -o get-platformio.py https://raw.githubusercontent.com/platformio/platformio-core-installer/master/get-platformio.py
   python3 get-platformio.py
   ```
   Then put `pio` on the PATH. The installer prints the folder (usually `~/.platformio/penv/bin`). Either add it to PATH, or link the tools into `~/.local/bin`:
   ```bash
   mkdir -p ~/.local/bin
   ln -s ~/.platformio/penv/bin/platformio ~/.local/bin/platformio
   ln -s ~/.platformio/penv/bin/pio ~/.local/bin/pio
   ```
   Make sure `~/.local/bin` is in PATH (`export PATH=$PATH:$HOME/.local/bin`).
2. **Homebrew (macOS):** `brew install platformio`
3. **pip (CI and containers only):** `python3 -m pip install -U platformio`

Also tell the user:
- The VS Code PlatformIO IDE extension includes the CLI. Without the extension, use the installer script.
- Linux needs udev rules to upload to boards without sudo. See `core/installation/udev-rules.md` in the docs.
- Official guide: https://docs.platformio.org/en/latest/core/installation/index.html

## 2. Core commands

| Task | Command |
|---|---|
| New project | `pio project init --board <id> [--ide vscode]` |
| Find a board ID | `pio boards <text>` |
| Build | `pio run` (one env: `-e <env>`) |
| Upload | `pio run -t upload [--upload-port <port>]` |
| Clean | `pio run -t clean` |
| Serial monitor | `pio device monitor [-b 115200] [-p <port>]` |
| List serial ports | `pio device list` |
| Unit tests | `pio test [-e <env>]` |
| Static analysis | `pio check` |
| Debug | `pio debug` |
| Search libraries | `pio pkg search <text>` |
| Install libraries | `pio pkg install [-l <lib>]` |
| Update everything | `pio pkg update` |
| Compilation database | `pio run -t compiledb` |

Run `pio <command> --help` for exact flags.

## 3. platformio.ini

```ini
[platformio]
default_envs = esp32dev

[env]                      ; shared by all envs
framework = arduino
monitor_speed = 115200
lib_deps =
    bblanchon/ArduinoJson@^7

[env:esp32dev]
platform = espressif32
board = esp32dev

[env:uno]
platform = atmelavr
board = uno
build_flags = -DDEBUG=1
```

Common keys: `platform`, `board`, `framework`, `build_flags`, `lib_deps`, `upload_port`, `upload_protocol`, `monitor_speed`, `board_build.*`, `extends`, `test_framework`.

Rules that prevent most errors:
- Each `[env:name]` is one build target. Values in `[env]` apply to all of them. Use `extends = base_section` to share more.
- Pin versions: `platform = espressif32@^6.0`, `lib_deps = name@^1.2.3`.
- Indent each line of a multi-line value under the key.
- Look up the board ID with `pio boards`. Do not guess it.
- Never put secrets in platformio.ini. Use `${sysenv.NAME}` to read an environment variable.

## 4. Read the full docs when the quick facts are not enough

For option details, board and platform pages, frameworks, or error causes, search the official docs as Markdown instead of guessing from memory:

```bash
DOCS="$(bash <this-skill-dir>/scripts/fetch_docs.sh | tail -1)"
```

The script downloads the latest release zip (about 4 MB) once and keeps it in `~/.cache/platformio-docs-markdown/`. Later calls reuse the cache. Add `--refresh` to get a new copy. The download is public and read-only, so you do not need to ask first.

Then search. Do not read whole files. The folder has about 1,900 files.

```bash
grep -rli "lib_deps" "$DOCS" | head          # find the page
grep -rn "upload_protocol" "$DOCS/projectconf" | head
```

Folder map:
- `projectconf/` - every `platformio.ini` option (`projectconf/sections/env/options/...`)
- `core/userguide/` - every `pio` command (`cmd_run.md`, `device/`, `pkg/`)
- `core/installation/` - install, udev rules, proxy, troubleshooting
- `boards/` - one page per board, by vendor
- `platforms/` - one page per platform (espressif32, atmelavr, ststm32, ...)
- `frameworks/` - Arduino, ESP-IDF, Zephyr, and others
- `tutorials/` - step-by-step guides by platform and board
- `faq/` - common problems
- `librarymanager/`, `scripting/`, `advanced/` - registry, extra scripts, build system

If the download fails (no network), use the live docs at https://docs.platformio.org/ and tell the user.

## 5. Working rules

- Run `pio run` after any edit to platformio.ini and report the real result.
- Before upload, run `pio device list` and check the port with the user if more than one device shows.
- State a board, platform or option name as valid only after you find it in `pio boards` or in the docs.
