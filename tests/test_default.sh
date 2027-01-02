# ani-id-cli default launcher tests: v5 is the default source.
# Each fake version prints its own name so the selected script is visible.
# PATH is trimmed so an installed ani-id-cli-vN cannot leak into these tests.

_tmp_default="$(mktemp -d 2>/dev/null || mktemp -d -t ani-id-default)"
cp ../ani-id-cli "$_tmp_default/ani-id-cli"
chmod 755 "$_tmp_default/ani-id-cli"
for _v in 1 2 3 4 5; do
    printf '#!/bin/sh\nprintf "v%s %%s\\n" "$*"\n' "$_v" >"$_tmp_default/ani-id-cli-v$_v"
    chmod 755 "$_tmp_default/ani-id-cli-v$_v"
done

_path="/usr/bin:/bin"
_empty_config="$_tmp_default/empty-config"
assert_eq "v5 one piece" "$(XDG_CONFIG_HOME="$_empty_config" PATH="$_path" "$_tmp_default/ani-id-cli" one piece)" \
    "default launcher runs v5 by default"
assert_eq "v3 one piece" "$(ANI_ID_DEFAULT=v3 XDG_CONFIG_HOME="$_empty_config" PATH="$_path" "$_tmp_default/ani-id-cli" one piece)" \
    "default launcher accepts a vN override"
assert_eq "v2 one piece" "$(ANI_ID_DEFAULT=2 XDG_CONFIG_HOME="$_empty_config" PATH="$_path" "$_tmp_default/ani-id-cli" one piece)" \
    "default launcher accepts a numeric override"
assert_eq "v5 one piece" "$(ANI_ID_DEFAULT=v5 XDG_CONFIG_HOME="$_empty_config" PATH="$_path" "$_tmp_default/ani-id-cli" one piece)" \
    "default launcher accepts v5 override"
assert_eq "v5 one piece" "$(ANI_ID_DEFAULT=5 XDG_CONFIG_HOME="$_empty_config" PATH="$_path" "$_tmp_default/ani-id-cli" one piece)" \
    "default launcher accepts numeric 5 override"

ln -s "$_tmp_default/ani-id-cli" "$_tmp_default/launcher-link"
assert_eq "v5 one piece" "$(XDG_CONFIG_HOME="$_empty_config" PATH="$_path" "$_tmp_default/launcher-link" one piece)" \
    "default launcher follows a symlink to find its siblings"

assert_eq "1" "$(ANI_ID_DEFAULT=v9 XDG_CONFIG_HOME="$_empty_config" PATH="$_path" "$_tmp_default/ani-id-cli" 2>/dev/null; echo $?)" \
    "default launcher rejects an unknown version"

# Config-file default, tested while the fake version scripts still exist.
mkdir -p "$_tmp_default/config/ani-id-cli"
printf 'v2\n' >"$_tmp_default/config/ani-id-cli/default"
assert_eq "v2 one piece" \
    "$(XDG_CONFIG_HOME="$_tmp_default/config" PATH="$_path" "$_tmp_default/ani-id-cli" one piece)" \
    "launcher reads the configured default source"
assert_eq "v3 one piece" \
    "$(ANI_ID_DEFAULT=v3 XDG_CONFIG_HOME="$_tmp_default/config" PATH="$_path" "$_tmp_default/ani-id-cli" one piece)" \
    "ANI_ID_DEFAULT overrides the configured default"

printf 'v5\n' >"$_tmp_default/config/ani-id-cli/default"
assert_eq "v5 one piece" \
    "$(XDG_CONFIG_HOME="$_tmp_default/config" PATH="$_path" "$_tmp_default/ani-id-cli" one piece)" \
    "launcher reads v5 from the config file"

printf '5\n' >"$_tmp_default/config/ani-id-cli/default"
assert_eq "v5 one piece" \
    "$(XDG_CONFIG_HOME="$_tmp_default/config" PATH="$_path" "$_tmp_default/ani-id-cli" one piece)" \
    "launcher reads numeric 5 from the config file"

printf 'nope\n' >"$_tmp_default/config/ani-id-cli/default"
assert_eq "v5 one piece" \
    "$(XDG_CONFIG_HOME="$_tmp_default/config" PATH="$_path" "$_tmp_default/ani-id-cli" one piece)" \
    "an invalid configured default falls back to v5"

printf 'v3\n' >"$_tmp_default/custom-default"
assert_eq "v3 one piece" \
    "$(ANI_ID_CONFIG="$_tmp_default/custom-default" PATH="$_path" "$_tmp_default/ani-id-cli" one piece)" \
    "ANI_ID_CONFIG points at a custom default file"

rm -f "$_tmp_default"/ani-id-cli-v*
_err="$(ANI_ID_DEFAULT=v1 PATH="$_path" "$_tmp_default/ani-id-cli" 2>&1)"
assert_eq "1" "$(ANI_ID_DEFAULT=v1 PATH="$_path" "$_tmp_default/ani-id-cli" >/dev/null 2>&1; echo $?)" \
    "default launcher fails when the chosen version is missing"
assert_contains "ani-id-cli-v1 is not installed" "$_err" \
    "default launcher explains which version is missing"

rm -rf "$_tmp_default"
