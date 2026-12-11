# ani-id-cli installer — Design

Date: 2026-12-11
Status: approved

## Intent

Add an installer to the `ani-id-cli` repository that lets the user choose
which source version to install: v1 (otakudesu), v2 (nimegami), v3
(anime-indo), v4 (mirainime), or all of them. v4 is the default and is
labelled **Recommended** everywhere the choice is shown.

The installer ships in two languages, Indonesian and English, with the same
behaviour in both.

## Why

The README currently asks people to copy files by hand. New users do not
know that v4 is the recommended source, and picking another source means
knowing which script name to copy. An installer makes the choice explicit
and keeps the launcher working with the chosen source.

## Goals

- `install.sh` at the repository root, POSIX `sh`, no `sudo`.
- Interactive menu when run in a terminal, with v4 marked Recommended and
  selected by Enter.
- Non-interactive flags so the same installer works in docs, scripts, and
  CI: `--version`, `--prefix`, `--yes`, `--no-deps`.
- Install the launcher and the chosen source version(s); install all four
  with `--version all`.
- Remember the chosen source so the launcher uses it after installation.
- English and Indonesian UI, chosen by `--lang en|id` or the locale.
- Download mode for `curl … | sh` when the scripts are not next to the
  installer.
- Check the runtime dependencies and print install hints, without failing
  the installation.
- Tests for default choice, explicit choice, all sources, config file,
  languages, invalid input, and the download path.

## Non-goals

- Installing `fzf`, `mpv`, `yt-dlp`, or system packages. Only hints.
- `sudo`, system-wide installs, or editing shell rc files.
- Uninstalling. Removal stays a documented manual step.
- Installing the future GUI. This design covers the CLI scripts only.
- Windows.

## Approaches considered

1. **One installer with two language packs and an Indonesian wrapper
   (chosen).** All logic lives in `install.sh`; `--lang` selects the
   strings and `install.id.sh` is a thin entry point that forces
   Indonesian. No duplicated install logic, and both languages stay in
   sync.
2. **Two full scripts, `install.sh` and `install.id.sh`.** Easy to read in
   isolation, but every bug fix and flag would have to be made twice.
   Rejected.
3. **English-only installer with an Indonesian README.** Smallest change,
   but does not meet the request for two languages in the installer
   itself.

## Behaviour

### Entry points

```sh
sh install.sh                 # menu in the terminal, locale language
sh install.sh --lang id       # Indonesian
sh install.id.sh              # Indonesian wrapper
curl -fsSL …/install.sh | sh  # non-interactive: v4
curl -fsSL …/install.sh | sh -s -- --version v3
```

`install.id.sh` works from a clone (runs the sibling `install.sh --lang id`)
and when piped (downloads `install.sh` to a temp file, then runs it).

### Interactive menu

```text
Instal ani-id-cli

  1) v4 — mirainime.com   (Recommended)
  2) v3 — anime-indo.lol
  3) v2 — nimegami.id
  4) v1 — otakudesu.blog
  5) semua sumber (v1–v4)

Pilih [1]:
```

- Enter selects 1 (v4).
- Invalid input prints an error and shows the menu again.
- After the choice, a summary is shown and confirmed (`[Y/n]`, default yes).
- The menu only appears when stdin is a terminal, or when `--interactive`
  is passed (used by tests). `--yes` and piped input never prompt.

### Non-interactive rules

- No `--version` and no terminal → v4.
- `--version v4|v3|v2|v1|all`, also accepts `4|3|2|1`.
- `--prefix DIR` overrides the install directory.
- `--yes` skips the confirmation and the menu.
- `--no-deps` skips dependency checks.
- `--list` prints the five choices and exits.
- `--lang en|id` selects the language; otherwise `LC_ALL`/`LC_MESSAGES`/
  `LANG` starting with `id` selects Indonesian, everything else English.
- `-h`/`--help` prints usage in the selected language.

### Install location

- Default: `$PREFIX/bin` when `$PREFIX` looks like Termux
  (`/data/data/com.termux/*`), otherwise `~/.local/bin`.
- `--prefix` is created if missing; `~` is expanded.
- Files are installed with mode 755. Existing files are overwritten, so
  re-running the installer is safe. History directories are untouched.
- After installation, the installer checks whether the prefix is in `PATH`
  and prints an `export PATH=…` line if it is not.

### Default source memory

- The installer writes the chosen version to
  `${ANI_ID_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/ani-id-cli/default}`,
  one line, e.g. `v2`. For `all`, it writes `v4`.
- The launcher reads that file only when `ANI_ID_DEFAULT` is unset.
  Precedence: `ANI_ID_DEFAULT` → config file → `v4`.
- Invalid config content is ignored (fall back to v4).

### Source files

- If the installer is run from a checkout, it copies the sibling
  `ani-id-cli` and `ani-id-cli-vN` files.
- Otherwise it downloads the needed files from
  `${ANI_ID_INSTALL_URL:-https://raw.githubusercontent.com/Zoltraak57/ani-id-cli/main}`
  into a temp directory.
- Every downloaded file is checked with `sh -n` and for the `ani-id-cli`
  marker before installation. A failed download leaves no partial install.
- The temp directory is removed on exit.

### Verification and dependencies

- After installing, run each installed `ani-id-cli-vN --version` and the
  launcher `--version`; a non-empty result is required.
- Dependency check (unless `--no-deps`): `curl`, a menu program
  (`fzf`/`rofi`/`dmenu`), and `mpv`/`vlc`. On Termux the player check is
  skipped because the player is an APK. `yt-dlp` is recommended for
  downloads. Missing tools produce a warning with a package-manager hint,
  not a failure.

## Files

- Create: `install.sh` — installer, language packs, menu, flags, download
  and verification.
- Create: `install.id.sh` — Indonesian entry point.
- Modify: `ani-id-cli` — read the default from the config file.
- Create: `tests/test_install.sh` — end-to-end installer tests.
- Modify: `tests/test_default.sh` — config precedence tests.
- Modify: `README.md`, `README.id.md` — quick install, menu, flags,
  language commands, `ANI_ID_CONFIG`.

## Tests

`tests/test_install.sh` runs the installer with a temporary `HOME`,
`XDG_CONFIG_HOME`, and prefix, using `--no-deps` and `--yes`:

- default (no `--version`) installs launcher + v4 and writes `v4`;
- `--version v2` installs launcher + v2 only and writes `v2`;
- launcher then reports v2's version;
- `--version all` installs all five files and writes `v4`;
- `--version 3` is accepted as v3;
- `--version v9` exits non-zero and installs nothing;
- prefix with a space works;
- `--list` and `--help` contain the expected English and Indonesian text;
- `--interactive` with `2` installs v2; Enter installs v4; invalid input
  retries;
- `install.id.sh` forces Indonesian from a checkout;
- download mode works with `ANI_ID_INSTALL_URL=file://<repo>`;
- PATH warning appears when the prefix is not in `PATH`.

`tests/test_default.sh` additionally covers:

- config `v2` → launcher runs v2;
- `ANI_ID_DEFAULT=v3` overrides config `v2`;
- invalid config falls back to v4;
- `ANI_ID_CONFIG` points at a custom file.

## Decisions left to the builder

- Exact wording of the help and warning lines, as long as both languages
  say the same thing.
- The dependency hint commands per package manager.
- Whether `install.id.sh` downloads `install.sh` with `curl` or `wget`
  when run remotely; `curl` is already a project dependency.
