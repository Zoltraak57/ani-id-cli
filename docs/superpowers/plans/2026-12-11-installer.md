# ani-id-cli Installer Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a bilingual installer that lets the user pick which ani-id-cli source version to install, with v4 marked Recommended.

**Architecture:** One POSIX `sh` installer holds both language packs and all logic. It copies scripts from a checkout or downloads them, writes the chosen default for the launcher, and verifies the result. A thin `install.id.sh` wrapper forces Indonesian.

**Tech Stack:** POSIX `sh`, `curl`, `install`/`cp`, existing `tests/run.sh` harness.

**Spec:** `docs/superpowers/specs/2026-12-11-installer-design.md`

## Global Constraints

- POSIX `sh` only: no bash arrays, no `local`, no `[[`.
- No `sudo`, no system-wide installs, no editing shell rc files.
- v4 (mirainime.com) is the default and is labelled **Recommended** / **Rekomendasi**.
- `--yes` and piped stdin never prompt; `--interactive` forces the menu.
- Every user-facing line exists in English and Indonesian.
- Installation must be idempotent and must not touch history directories.
- Existing CLI flags and interactive behaviour must not change.
- The test suite stays network-free; the download test uses `file://`.

## Review Focus

- Piped `curl … | sh` must not hang on a prompt; it installs v4.
- A failed download must leave no partial install in the prefix.
- Config written by the installer must never leak into the real `$HOME` during tests.
- Paths containing spaces must install correctly.
- Missing optional tools (fzf, mpv) must warn but still install.
- The launcher must keep working with no config file and with invalid config content.
- Indonesian locale names (`id_ID.UTF-8`) must select Indonesian.

---

### Task 1: Launcher reads its default from a config file

**Files:**
- Modify: `ani-id-cli:8-21`
- Test: `tests/test_default.sh`

**Interfaces:**
- Consumes: `ANI_ID_DEFAULT`, `ANI_ID_CONFIG`, `XDG_CONFIG_HOME`, `HOME`.
- Produces: default resolution order `ANI_ID_DEFAULT` → `ANI_ID_CONFIG`/`XDG_CONFIG_HOME/ani-id-cli/default` → `v4`; invalid config content falls back to `v4`.

- [ ] **Step 1: Write the failing tests**

Append to `tests/test_default.sh` before the final `rm -rf "$_tmp_default"`:

```sh
mkdir -p "$_tmp_default/config/ani-id-cli"
printf 'v2\n' >"$_tmp_default/config/ani-id-cli/default"
assert_eq "v2 one piece" \
    "$(XDG_CONFIG_HOME="$_tmp_default/config" PATH="$_path" "$_tmp_default/ani-id-cli" one piece)" \
    "launcher reads the configured default source"
assert_eq "v3 one piece" \
    "$(ANI_ID_DEFAULT=v3 XDG_CONFIG_HOME="$_tmp_default/config" PATH="$_path" "$_tmp_default/ani-id-cli" one piece)" \
    "ANI_ID_DEFAULT overrides the configured default"

printf 'nope\n' >"$_tmp_default/config/ani-id-cli/default"
assert_eq "v4 one piece" \
    "$(XDG_CONFIG_HOME="$_tmp_default/config" PATH="$_path" "$_tmp_default/ani-id-cli" one piece)" \
    "an invalid configured default falls back to v4"

printf 'v3\n' >"$_tmp_default/custom-default"
assert_eq "v3 one piece" \
    "$(ANI_ID_CONFIG="$_tmp_default/custom-default" PATH="$_path" "$_tmp_default/ani-id-cli" one piece)" \
    "ANI_ID_CONFIG points at a custom default file"
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `cd tests && sh run.sh 2>&1 | grep -A2 'configured default'`
Expected: `not ok` for the config tests; the launcher still runs v4.

- [ ] **Step 3: Implement config lookup in `ani-id-cli`**

Replace the first assignment with:

```sh
default_version="${ANI_ID_DEFAULT:-}"
if [ -z "$default_version" ]; then
    _default_file="${ANI_ID_CONFIG:-${XDG_CONFIG_HOME:-${HOME:-}/.config}/ani-id-cli/default}"
    if [ -r "$_default_file" ]; then
        _default_version="$(sed -n '1p' "$_default_file" 2>/dev/null | tr -d ' \t\r')"
        [ -n "$_default_version" ] && default_version="$_default_version"
    fi
fi
default_version="${default_version:-v4}"
```

Update the header comment to mention the config file and keep the existing
`case` validation, which rejects bad values and exits.

- [ ] **Step 4: Run the tests to verify they pass**

Run: `cd tests && sh run.sh`
Expected: `136 tests, 0 failures` (or the new total) with all default-launcher tests green.

- [ ] **Step 5: Commit**

```bash
git add ani-id-cli tests/test_default.sh
git commit -m "feat: let the launcher read its default source from config"
```

---

### Task 2: Installer core and non-interactive installs

**Files:**
- Create: `install.sh`
- Create: `tests/test_install.sh`

**Interfaces:**
- Consumes: `ani-id-cli`, `ani-id-cli-v1`…`v4`, the version strings inside those files.
- Produces: `install.sh` with flags `--version`, `--prefix`, `--lang`, `--yes`, `--no-deps`, `--list`, `--interactive` (parsed; menu added in Task 3), `-h`/`--help`; config file written to `${ANI_ID_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/ani-id-cli/default}`.

- [ ] **Step 1: Write the failing tests**

Create `tests/test_install.sh` with a helper that runs the installer in an
isolated home. Every case ends by cleaning its temp directory.

```sh
# Installer end-to-end tests. No network: local checkout or file:// URLs.

_install_version() {
    sed -n 's/^version_number="\([^"]*\)".*/\1/p' "../$1" | head -n 1
}

_install_new() {
    _install_tmp="$(mktemp -d 2>/dev/null || mktemp -d -t ani-id-install)"
    mkdir -p "$_install_tmp/home" "$_install_tmp/config" "$_install_tmp/bin"
    _install_out=""
    _install_status=0
}

_install_run() {
    _install_status=0
    _install_out="$(HOME="$_install_tmp/home" \
        XDG_CONFIG_HOME="$_install_tmp/config" \
        PATH="/usr/bin:/bin" \
        sh ../install.sh --prefix "$_install_tmp/bin" --no-deps "$@" </dev/null 2>&1)" ||
        _install_status=$?
}

_install_clean() {
    rm -rf "$_install_tmp"
}

# Default: launcher + v4, config says v4.
_install_new
_install_run --yes --lang en
assert_eq "0" "$_install_status" "installer succeeds non-interactively"
assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli" ] && echo yes)" \
    "installer installs the launcher"
assert_eq "$(_install_version ani-id-cli-v4)" \
    "$("$_install_tmp/bin/ani-id-cli-v4" --version)" \
    "default install selects v4"
assert_eq "v4" "$(cat "$_install_tmp/config/ani-id-cli/default")" \
    "default install writes v4 to the config"
assert_contains "export PATH" "$_install_out" \
    "installer warns when the prefix is not in PATH"
mkdir -p "$_install_tmp/state/ani-id-cli-v4"
printf 'keep-me\n' >"$_install_tmp/state/ani-id-cli-v4/history"
_install_run --yes --lang en
assert_eq "0" "$_install_status" "re-running the installer succeeds"
assert_eq "keep-me" "$(cat "$_install_tmp/state/ani-id-cli-v4/history")" \
    "re-running the installer does not touch history"
_install_clean

# Explicit v2: only launcher + v2, config says v2.
_install_new
_install_run --yes --lang en --version v2
assert_eq "0" "$_install_status" "installer accepts --version v2"
assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli-v2" ] && echo yes)" \
    "explicit install places v2"
assert_eq "no" "$([ -e "$_install_tmp/bin/ani-id-cli-v4" ] && echo yes || echo no)" \
    "explicit install does not place v4"
assert_eq "$(_install_version ani-id-cli-v2)" \
    "$("$_install_tmp/bin/ani-id-cli" --version)" \
    "launcher uses the installed v2"
assert_eq "v2" "$(cat "$_install_tmp/config/ani-id-cli/default")" \
    "explicit install writes v2 to the config"
_install_clean

# Numeric version and all sources.
_install_new
_install_run --yes --lang en --version 3
assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli-v3" ] && echo yes)" \
    "numeric --version 3 installs v3"
_install_clean

_install_new
_install_run --yes --lang en --version all
for _v in 1 2 3 4; do
    assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli-v$_v" ] && echo yes)" \
        "--version all installs v$_v"
done
assert_eq "v4" "$(cat "$_install_tmp/config/ani-id-cli/default")" \
    "--version all keeps v4 as the default"
_install_clean

# Invalid version installs nothing.
_install_new
_install_run --yes --lang en --version v9
assert_eq "1" "$_install_status" "an unknown version exits non-zero"
assert_eq "no" "$([ -e "$_install_tmp/bin/ani-id-cli" ] && echo yes || echo no)" \
    "an unknown version installs nothing"
_install_clean

# Prefix with a space.
_install_new
_install_out="$(HOME="$_install_tmp/home" XDG_CONFIG_HOME="$_install_tmp/config" \
    PATH="/usr/bin:/bin" sh ../install.sh --prefix "$_install_tmp/my bin" \
    --version v4 --yes --no-deps --lang en </dev/null 2>&1)"
assert_eq "yes" "$([ -x "$_install_tmp/my bin/ani-id-cli" ] && echo yes)" \
    "installer handles a prefix containing a space"
_install_clean

# List and help in both languages.
_install_new
_list_en="$(PATH="/usr/bin:/bin" sh ../install.sh --list --lang en 2>&1)"
assert_contains "Recommended" "$_list_en" "--list marks v4 as Recommended in English"
assert_contains "mirainime.com" "$_list_en" "--list shows the v4 source name"
_list_id="$(PATH="/usr/bin:/bin" sh ../install.sh --list --lang id 2>&1)"
assert_contains "Rekomendasi" "$_list_id" "--list marks v4 as Rekomendasi in Indonesian"
_help_id="$(PATH="/usr/bin:/bin" sh ../install.sh --help --lang id 2>&1)"
assert_contains "Pemakaian" "$_help_id" "--help is translated to Indonesian"
_lang_auto="$(LC_ALL= LC_MESSAGES= LANG=id_ID.UTF-8 PATH="/usr/bin:/bin" \
    sh ../install.sh --list 2>&1)"
assert_contains "Rekomendasi" "$_lang_auto" \
    "an Indonesian locale selects Indonesian automatically"
_install_clean
```

- [ ] **Step 2: Run the tests to verify they fail**

Run: `cd tests && sh run.sh 2>&1 | grep -A2 'installer'`
Expected: failures because `../install.sh` does not exist.

- [ ] **Step 3: Implement `install.sh` (core only)**

Create `install.sh` with this shape:

```sh
#!/bin/sh
# ani-id-cli installer — choose a source version, v4 recommended.
set -eu

version=""
prefix=""
lang=""
assume_yes=0
check_deps=1
want_list=0
want_help=0
want_interactive=0

default_url="${ANI_ID_INSTALL_URL:-https://raw.githubusercontent.com/Zoltraak57/ani-id-cli/main}"
config_home="${XDG_CONFIG_HOME:-${HOME:-}/.config}"
config_file="${ANI_ID_CONFIG:-$config_home/ani-id-cli/default}"

t() { case "$lang:$1" in
    en:help_usage) printf 'Usage: sh install.sh [options]' ;;
    id:help_usage) printf 'Pemakaian: sh install.sh [opsi]' ;;
    # …one arm per string, in both languages
esac; }
```

Implement, in this order:

1. Parse `--version`, `--version=*`, `--prefix`, `--prefix=*`, `--lang`,
   `--lang=*`, `--yes`, `--no-deps`, `--list`, `--interactive`, `-h`,
   `--help`; reject unknown flags with a translated error and exit 1.
2. Resolve the language: `--lang` wins; otherwise `LC_ALL`, `LC_MESSAGES`,
   then `LANG`, selecting `id` only when the value starts with `id` or
   `ID`; everything else is `en`. Reject any value outside `en|id`.
3. Print help or the list when requested, then exit 0.
4. Normalize `--version`: `1`→`v1` … `4`→`v4`, `v1`…`v4`, `all`; anything
   else prints a translated error and exits 1.
5. Choose the default prefix: `$PREFIX/bin` when `$PREFIX` starts with
   `/data/data/com.termux/`, otherwise `$HOME/.local/bin`. Expand a leading
   `~/` in `--prefix` and create it only after downloads succeed.
6. Resolve the source directory: if `$0` is a file and its directory has
   `ani-id-cli` and `ani-id-cli-v4`, use it; otherwise print a translated
   "download not available yet" error (real download lands in Task 4).
7. Build the file list: launcher plus `ani-id-cli-$version`, or all five
   for `all`.
8. Install each file with `install -m 755` when available, else
   `cp` + `chmod 755`.
9. Write `v1`…`v4` to the config file (`v4` for `all`); warn and continue
   if the config cannot be written.
10. Verify every installed version with `--version`, then verify the
    launcher; a failure prints a translated error and exits 1.
11. Print the installed paths, the default source, and the
    `export PATH=…` line when the prefix is not in `PATH`.

Localized strings needed now: usage/help, option descriptions, list entries,
unknown option, invalid language, invalid version, installed, default source,
verify failure, config write warning, PATH warning, done line.

Keep the language arms symmetric; every key used by code must exist in both
`en` and `id`.

- [ ] **Step 4: Run the tests to verify they pass**

Run: `cd tests && sh run.sh 2>&1 | tail -3`
Expected: `0 failures`, including the new installer tests.

Run: `sh -n install.sh`
Expected: no output.

- [ ] **Step 5: Commit**

```bash
git add install.sh tests/test_install.sh
git commit -m "feat: add non-interactive installer with source selection"
```

---

### Task 3: Interactive menu and Indonesian entry point

**Files:**
- Modify: `install.sh`
- Create: `install.id.sh`
- Test: `tests/test_install.sh`

**Interfaces:**
- Consumes: Task 2's option parsing, prefix, config, install and verify steps.
- Produces: `choose_version()` menu (default 1, retry on invalid), confirmation prompt, `install.id.sh` that runs `install.sh --lang id`.

- [ ] **Step 1: Write the failing tests**

Append to `tests/test_install.sh`:

```sh
# Interactive menu: choose v2.
_install_new
_install_out="$(printf '2\ny\n' | HOME="$_install_tmp/home" \
    XDG_CONFIG_HOME="$_install_tmp/config" PATH="/usr/bin:/bin" \
    sh ../install.sh --prefix "$_install_tmp/bin" --no-deps --interactive --lang en 2>&1)"
assert_eq "0" "$?" "interactive installer succeeds"
assert_contains "Recommended" "$_install_out" "interactive menu marks v4 as Recommended"
assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli-v2" ] && echo yes)" \
    "interactive menu installs the chosen v2"
assert_eq "v2" "$(cat "$_install_tmp/config/ani-id-cli/default")" \
    "interactive menu remembers v2"
_install_clean

# Interactive menu: Enter selects v4.
_install_new
_install_out="$(printf '\ny\n' | HOME="$_install_tmp/home" \
    XDG_CONFIG_HOME="$_install_tmp/config" PATH="/usr/bin:/bin" \
    sh ../install.sh --prefix "$_install_tmp/bin" --no-deps --interactive --lang en 2>&1)"
assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli-v4" ] && echo yes)" \
    "Enter in the interactive menu installs v4"
_install_clean

# Invalid choice retries, then installs v2.
_install_new
_install_out="$(printf '9\n2\ny\n' | HOME="$_install_tmp/home" \
    XDG_CONFIG_HOME="$_install_tmp/config" PATH="/usr/bin:/bin" \
    sh ../install.sh --prefix "$_install_tmp/bin" --no-deps --interactive --lang en 2>&1)"
assert_contains "Invalid choice" "$_install_out" \
    "interactive menu rejects an invalid choice"
assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli-v2" ] && echo yes)" \
    "interactive menu retries and installs v2"
_install_clean

# Declining the confirmation installs nothing.
_install_new
_install_out="$(printf '2\nn\n' | HOME="$_install_tmp/home" \
    XDG_CONFIG_HOME="$_install_tmp/config" PATH="/usr/bin:/bin" \
    sh ../install.sh --prefix "$_install_tmp/bin" --no-deps --interactive --lang en 2>&1)"
assert_eq "no" "$([ -e "$_install_tmp/bin/ani-id-cli" ] && echo yes || echo no)" \
    "declining the confirmation installs nothing"
_install_clean

# Indonesian wrapper.
_install_new
_install_out="$(HOME="$_install_tmp/home" XDG_CONFIG_HOME="$_install_tmp/config" \
    PATH="/usr/bin:/bin" sh ../install.id.sh --prefix "$_install_tmp/bin" \
    --version v4 --yes --no-deps 2>&1)"
assert_contains "Terpasang" "$_install_out" "install.id.sh forces Indonesian"
assert_eq "v4" "$(cat "$_install_tmp/config/ani-id-cli/default")" \
    "install.id.sh still installs the requested source"
_install_clean
```

- [ ] **Step 2: Run the tests to verify they fail**

Run: `cd tests && sh run.sh 2>&1 | grep -A2 'interactive'`
Expected: failures; the menu and wrapper do not exist.

- [ ] **Step 3: Implement the menu and wrapper**

In `install.sh`:

- Add `ask()` that writes the prompt to stderr and reads one line from
  stdin. Use `IFS= read -r _answer || _answer=""`; an empty answer uses the
  provided default.
- Add `choose_version()` that prints the five options with the source names
  and `t recommended` on v4, reads a choice, maps `1`–`5`, retries on
  anything else, and treats an empty line as `1`.
- Interactive when `want_interactive=1`, or when stdin is a TTY and
  `assume_yes=0`; otherwise use `v4` when `--version` is absent.
- When interactive and not `--yes`, print a summary (chosen files, prefix)
  and ask `t confirm_prompt` with default `y`; `n`/`N` prints
  `t cancelled` and exits 0.
- `--yes` suppresses both the menu and the confirmation.
- In `install.id.sh`, resolve the sibling `install.sh` when running from a
  checkout and `exec sh "$_dir/install.sh" --lang id "$@"`; otherwise print
  a translated "download not available yet" error until Task 4 wires the
  remote path.

Use `Terpasang:` for the Indonesian install line so the wrapper test has a
stable string.

- [ ] **Step 4: Run the tests to verify they pass**

Run: `cd tests && sh run.sh 2>&1 | tail -3`
Expected: `0 failures`.

Run: `sh -n install.sh && sh -n install.id.sh`
Expected: no output.

- [ ] **Step 5: Commit**

```bash
git add install.sh install.id.sh tests/test_install.sh
git commit -m "feat: add interactive installer menu and Indonesian entry point"
```

---

### Task 4: Download mode, dependency hints, and documentation

**Files:**
- Modify: `install.sh`
- Modify: `install.id.sh`
- Modify: `tests/test_install.sh`
- Modify: `README.md`
- Modify: `README.id.md`

**Interfaces:**
- Consumes: Task 2/3 installer flow.
- Produces: `ANI_ID_INSTALL_URL` download mode, dependency hints, README quick-install sections and `ANI_ID_CONFIG` documentation.

- [ ] **Step 1: Write the failing tests**

Append to `tests/test_install.sh`:

```sh
# Download mode: run install.sh alone against a file:// base.
_install_new
mkdir -p "$_install_tmp/alone"
cp ../install.sh "$_install_tmp/alone/install.sh"
_install_out="$(HOME="$_install_tmp/home" XDG_CONFIG_HOME="$_install_tmp/config" \
    PATH="/usr/bin:/bin" ANI_ID_INSTALL_URL="file://$(cd .. && pwd)" \
    sh "$_install_tmp/alone/install.sh" --prefix "$_install_tmp/bin" \
    --version v4 --yes --no-deps --lang en </dev/null 2>&1)"
assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli-v4" ] && echo yes)" \
    "download mode installs v4 from ANI_ID_INSTALL_URL"
_install_clean

# Failed download leaves no partial install.
_install_new
mkdir -p "$_install_tmp/alone" "$_install_tmp/empty"
cp ../install.sh "$_install_tmp/alone/install.sh"
_install_out="$(HOME="$_install_tmp/home" XDG_CONFIG_HOME="$_install_tmp/config" \
    PATH="/usr/bin:/bin" ANI_ID_INSTALL_URL="file://$_install_tmp/empty" \
    sh "$_install_tmp/alone/install.sh" --prefix "$_install_tmp/bin" \
    --version v4 --yes --no-deps --lang en </dev/null 2>&1)"
assert_eq "1" "$?" "a failed download exits non-zero"
assert_eq "no" "$([ -e "$_install_tmp/bin/ani-id-cli" ] && echo yes || echo no)" \
    "a failed download leaves no partial install"
_install_clean

# Missing fzf warns but installs; --no-deps silences the warning.
_install_new
mkdir -p "$_install_tmp/tools"
for _c in sh install mkdir dirname basename mktemp sed grep tr head cat rm chmod cp readlink env; do
    _p="$(command -v "$_c" 2>/dev/null)" && ln -s "$_p" "$_install_tmp/tools/$_c"
done
_install_out="$(HOME="$_install_tmp/home" XDG_CONFIG_HOME="$_install_tmp/config" \
    PATH="$_install_tmp/tools" sh ../install.sh --prefix "$_install_tmp/bin" \
    --version v4 --yes --lang en </dev/null 2>&1)"
assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli-v4" ] && echo yes)" \
    "missing dependencies do not block installation"
assert_contains "fzf" "$_install_out" "missing fzf produces a hint"
_install_clean

# --no-deps silences the dependency warnings.
_install_new
mkdir -p "$_install_tmp/tools"
for _c in sh install mkdir dirname basename mktemp sed grep tr head cat rm chmod cp readlink env; do
    _p="$(command -v "$_c" 2>/dev/null)" && ln -s "$_p" "$_install_tmp/tools/$_c"
done
_install_out="$(HOME="$_install_tmp/home" XDG_CONFIG_HOME="$_install_tmp/config" \
    PATH="$_install_tmp/tools" sh ../install.sh --prefix "$_install_tmp/bin" \
    --version v4 --yes --no-deps --lang en </dev/null 2>&1)"
case "$_install_out" in
    *fzf*) _no_deps_hint="yes" ;;
    *) _no_deps_hint="no" ;;
esac
assert_eq "no" "$_no_deps_hint" "--no-deps skips dependency hints"
_install_clean

# Indonesian wrapper downloads install.sh when run alone.
_install_new
mkdir -p "$_install_tmp/alone"
cp ../install.id.sh "$_install_tmp/alone/install.id.sh"
_install_out="$(HOME="$_install_tmp/home" XDG_CONFIG_HOME="$_install_tmp/config" \
    PATH="/usr/bin:/bin" ANI_ID_INSTALL_URL="file://$(cd .. && pwd)" \
    sh "$_install_tmp/alone/install.id.sh" --prefix "$_install_tmp/bin" \
    --version v4 --yes --no-deps </dev/null 2>&1)"
assert_contains "Terpasang" "$_install_out" \
    "install.id.sh keeps Indonesian when downloaded"
_install_clean
```

The `PATH` farm needs `install`, `mkdir`, `dirname`, `mktemp`, `sed`,
`grep`, `tr`, `head`, `cat`, `rm`, `chmod`, `cp`, `readlink`, and `sh`.
Adjust the list only if the implementation needs another tool.

- [ ] **Step 2: Run the tests to verify they fail**

Run: `cd tests && sh run.sh 2>&1 | grep -A2 'download\|fzf'`
Expected: download-mode failures; dependency hints absent.

- [ ] **Step 3: Implement download mode and dependency checks**

In `install.sh`:

- When the local source directory is missing, create a temp directory,
  download each needed file from `ANI_ID_INSTALL_URL` with
  `curl -fsSL "$url/$file" -o "$tmp/$file"`, and fail with a translated
  error if any download fails.
- Before installing, check every downloaded file with `sh -n` and
  `grep -q 'ani-id-cli'`; remove the temp directory on exit with a `trap`.
- Keep the prefix creation after all downloads succeed, so a failure leaves
  nothing behind.
- Add `check_deps()` unless `--no-deps`: require `curl`, one of
  `fzf`/`rofi`/`dmenu`, and one of `mpv`/`vlc` (skip the player check when
  `$PREFIX` is a Termux prefix). Recommend `yt-dlp`. Each missing tool
  prints a translated warning and, when a package manager is detected, a
  hint (`apt install`, `pacman -S`, `dnf install`, `brew install`,
  `pkg install`).
- `check_deps()` must always return 0.

In `install.id.sh`, when no sibling `install.sh` exists, download
`install.sh` from `ANI_ID_INSTALL_URL` to a temp file, check `sh -n`, run it
with `--lang id "$@"`, and clean up.

- [ ] **Step 4: Update the READMEs**

In `README.md`, add this after `## Install` and before `### Tier 1`:

```markdown
### Quick install

Linux, macOS, and Termux:

```sh
curl -fsSL https://raw.githubusercontent.com/Zoltraak57/ani-id-cli/main/install.sh | sh
```

This installs the launcher and **v4 (mirainime.com)**, the recommended
source. To choose another source, run the installer locally and pick from
the menu:

```sh
sh install.sh
```

Or pass the choice directly:

```sh
curl -fsSL https://raw.githubusercontent.com/Zoltraak57/ani-id-cli/main/install.sh | sh -s -- --version v3
```

| Flag | Default | Description |
| --- | --- | --- |
| `--version v4\|v3\|v2\|v1\|all` | `v4` | Source to install |
| `--prefix DIR` | `~/.local/bin` | Install directory |
| `--lang en\|id` | locale | Installer language |
| `--yes` | off | Skip the menu and confirmation |
| `--no-deps` | off | Skip dependency checks |
| `--list` | | List the sources |
```

Add `| `ANI_ID_CONFIG` | `~/.config/ani-id-cli/default` | Default source file read by the launcher |`
to the environment table, and a sentence that the installer writes it.

Translate all of it for `README.id.md`, using `install.id.sh` in the
Indonesian quick-install command and `Rekomendasi` in the text.

- [ ] **Step 5: Run the full suite and syntax checks**

Run: `sh -n install.sh && sh -n install.id.sh && sh -n ani-id-cli`
Expected: no output.

Run: `cd tests && sh run.sh`
Expected: `0 failures`.

- [ ] **Step 6: Commit and push**

```bash
git add install.sh install.id.sh tests/test_install.sh README.md README.id.md
git commit -m "feat: add download mode, dependency hints, and installer docs"
git push origin main
```
