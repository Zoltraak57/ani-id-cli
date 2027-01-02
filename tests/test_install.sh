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

# Default: launcher + v1, config says v1.
_install_new
_install_run --yes --lang en
assert_eq "0" "$_install_status" "installer succeeds non-interactively"
assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli" ] && echo yes)" \
    "installer installs the launcher"
assert_eq "$(_install_version ani-id-cli-v1)" \
    "$(ANI_ID_CLI_LIB=0 "$_install_tmp/bin/ani-id-cli-v1" --version)" \
    "default install selects v1"
assert_eq "v1" "$(cat "$_install_tmp/config/ani-id-cli/default")" \
    "default install writes v1 to the config"
assert_contains "export PATH" "$_install_out" \
    "installer warns when the prefix is not in PATH"
mkdir -p "$_install_tmp/state/ani-id-cli"
printf 'keep-me\n' >"$_install_tmp/state/ani-id-cli/history"
_install_run --yes --lang en
assert_eq "0" "$_install_status" "re-running the installer succeeds"
assert_eq "keep-me" "$(cat "$_install_tmp/state/ani-id-cli/history")" \
    "re-running the installer does not touch history"
_install_clean

# Explicit v2: only launcher + v2, config says v2.
_install_new
_install_run --yes --lang en --version v2
assert_eq "0" "$_install_status" "installer accepts --version v2"
assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli-v2" ] && echo yes)" \
    "explicit install places v2"
assert_eq "no" "$([ -e "$_install_tmp/bin/ani-id-cli-v1" ] && echo yes || echo no)" \
    "explicit install does not place v1"
assert_eq "$(_install_version ani-id-cli-v2)" \
    "$(ANI_ID_CLI_LIB=0 XDG_CONFIG_HOME="$_install_tmp/config" "$_install_tmp/bin/ani-id-cli" --version)" \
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
for _v in 1 2 3 4 6; do
    assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli-v$_v" ] && echo yes)" \
        "--version all installs v$_v"
done
assert_eq "v1" "$(cat "$_install_tmp/config/ani-id-cli/default")" \
    "--version all keeps v1 as the default"
_install_clean

# Explicit v6 and numeric 6.
_install_new
_install_run --yes --lang en --version v6
assert_eq "0" "$_install_status" "installer accepts --version v6"
assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli-v6" ] && echo yes)" \
    "explicit install places v6"
assert_eq "no" "$([ -e "$_install_tmp/bin/ani-id-cli-v1" ] && echo yes || echo no)" \
    "explicit v6 install does not place v1"
assert_eq "$(_install_version ani-id-cli-v6)" \
    "$(ANI_ID_CLI_LIB=0 XDG_CONFIG_HOME="$_install_tmp/config" "$_install_tmp/bin/ani-id-cli" --version)" \
    "launcher uses the installed v6"
assert_eq "v6" "$(cat "$_install_tmp/config/ani-id-cli/default")" \
    "explicit v6 install writes v6 to the config"
_install_clean

_install_new
_install_run --yes --lang en --version 6
assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli-v6" ] && echo yes)" \
    "numeric --version 6 installs v6"
assert_eq "v6" "$(cat "$_install_tmp/config/ani-id-cli/default")" \
    "numeric --version 6 writes v6 to the config"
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
assert_contains "Recommended" "$_list_en" "--list marks v1 as Recommended in English"
assert_contains "otakudesu.show" "$_list_en" "--list shows the v1 source name"
assert_contains "sokuja.uk" "$_list_en" "--list shows the v6 source name"
_list_id="$(PATH="/usr/bin:/bin" sh ../install.sh --list --lang id 2>&1)"
assert_contains "Rekomendasi" "$_list_id" "--list marks v1 as Rekomendasi in Indonesian"
_help_id="$(PATH="/usr/bin:/bin" sh ../install.sh --help --lang id 2>&1)"
assert_contains "Pemakaian" "$_help_id" "--help is translated to Indonesian"
_lang_auto="$(LC_ALL= LC_MESSAGES= LANG=id_ID.UTF-8 PATH="/usr/bin:/bin" \
    sh ../install.sh --list 2>&1)"
assert_contains "Rekomendasi" "$_lang_auto" \
    "an Indonesian locale selects Indonesian automatically"
_install_clean

# Interactive menu: choose v2.
_install_new
_install_out="$(printf '2\ny\n' | HOME="$_install_tmp/home" \
    XDG_CONFIG_HOME="$_install_tmp/config" PATH="/usr/bin:/bin" \
    sh ../install.sh --prefix "$_install_tmp/bin" --no-deps --interactive --lang en 2>&1)"
assert_eq "0" "$?" "interactive installer succeeds"
assert_contains "Recommended" "$_install_out" "interactive menu marks v1 as Recommended"
assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli-v2" ] && echo yes)" \
    "interactive menu installs the chosen v2"
assert_eq "v2" "$(cat "$_install_tmp/config/ani-id-cli/default")" \
    "interactive menu remembers v2"
_install_clean

# Interactive menu: choose v6.
_install_new
_install_out="$(printf '5\ny\n' | HOME="$_install_tmp/home" \
    XDG_CONFIG_HOME="$_install_tmp/config" PATH="/usr/bin:/bin" \
    sh ../install.sh --prefix "$_install_tmp/bin" --no-deps --interactive --lang en 2>&1)"
assert_eq "0" "$?" "interactive v6 installer succeeds"
assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli-v6" ] && echo yes)" \
    "interactive menu choice 5 installs v6"
assert_eq "v6" "$(cat "$_install_tmp/config/ani-id-cli/default")" \
    "interactive menu remembers v6"
_install_clean

# Interactive menu: choose all now at 6.
_install_new
_install_out="$(printf '6\ny\n' | HOME="$_install_tmp/home" \
    XDG_CONFIG_HOME="$_install_tmp/config" PATH="/usr/bin:/bin" \
    sh ../install.sh --prefix "$_install_tmp/bin" --no-deps --interactive --lang en 2>&1)"
assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli-v6" ] && echo yes)" \
    "interactive menu choice 6 installs v6 with all"
assert_eq "v1" "$(cat "$_install_tmp/config/ani-id-cli/default")" \
    "interactive all keeps v1 as the default"
_install_clean

# Interactive menu: Enter selects v1.
_install_new
_install_out="$(printf '\ny\n' | HOME="$_install_tmp/home" \
    XDG_CONFIG_HOME="$_install_tmp/config" PATH="/usr/bin:/bin" \
    sh ../install.sh --prefix "$_install_tmp/bin" --no-deps --interactive --lang en 2>&1)"
assert_eq "yes" "$([ -x "$_install_tmp/bin/ani-id-cli-v1" ] && echo yes)" \
    "Enter in the interactive menu installs v1"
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
_install_out="$(printf '3\nn\n' | HOME="$_install_tmp/home" \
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

# Indonesian installer works standalone when copied alone (full installer,
# no longer downloads install.sh).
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
