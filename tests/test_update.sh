# ani-id-cli tests: version comparison and self-update.

assert_eq "0" "$(version_gt 0.3.0 0.2.9; echo $?)" \
    "version_gt accepts a newer patch version"
assert_eq "0" "$(version_gt 1.0 0.9.9; echo $?)" \
    "version_gt compares numeric parts, not strings"
assert_eq "1" "$(version_gt 0.3.0 0.3.0; echo $?)" \
    "version_gt rejects an equal version"
assert_eq "1" "$(version_gt 0.2.9 0.3.0; echo $?)" \
    "version_gt rejects an older version"
assert_eq "1" "$(version_gt 1.0.0 1.0; echo $?)" \
    "version_gt treats missing parts as zero"

# Every source keeps updating itself from its own published file, including
# old v1-v4 installs that were not migrated to the v5 default.
for _src_v in 1 2 3 4 5; do
    _src_url="$(ANI_ID_CLI_LIB=1 sh -c 'unset ANI_ID_UPDATE_URL; . "$1"; printf "%s" "$update_url"' _ "../ani-id-cli-v$_src_v")"
    assert_eq "https://raw.githubusercontent.com/Zoltraak57/ani-id-cli/main/ani-id-cli-v$_src_v" \
        "$_src_url" "v$_src_v keeps its own -U update URL"
done

_tmp_update="$(mktemp -d 2>/dev/null || mktemp -d -t ani-id-update)"
_copy="$_tmp_update/ani-id-cli"
_remote="$_tmp_update/remote.sh"

# Fake a newer release published upstream.
cp ../ani-id-cli-v1 "$_copy"
chmod 755 "$_copy"
printf '#!/bin/sh\n# ani-id-cli - test release\nversion_number="9.9.9"\n# otakudesu\n:\n' >"$_remote"

update_url="file://$_remote"
_out="$(self_update "$_copy" 2>&1)"
assert_contains "Updated ani-id-cli: $version_number -> 9.9.9" "$_out" \
    "self_update reports the version it installed"
assert_eq "9.9.9" "$(sed -n 's/^version_number="\([^"]*\)".*/\1/p' "$_copy")" \
    "self_update replaces the script with the newer release"
assert_eq "0" "$( [ -x "$_copy" ]; echo $?)" \
    "self_update keeps the script executable"

# The same version is a no-op.
cp ../ani-id-cli-v1 "$_copy"
printf '#!/bin/sh\n# ani-id-cli - test release\nversion_number="%s"\n# otakudesu\n:\n' \
    "$version_number" >"$_remote"
_out="$(self_update "$_copy" 2>&1)"
assert_contains "Already up to date ($version_number)" "$_out" \
    "self_update skips an identical version"
assert_eq "$version_number" \
    "$(sed -n 's/^version_number="\([^"]*\)".*/\1/p' "$_copy")" \
    "self_update leaves an up-to-date script alone"

# A downloaded file that is not the CLI must never be installed.
printf 'not a shell script\n' >"$_remote"
_out="$( (self_update "$_copy") 2>&1)"
assert_contains "does not look like ani-id-cli" "$_out" \
    "self_update rejects a file that is not ani-id-cli"
assert_eq "$version_number" \
    "$(sed -n 's/^version_number="\([^"]*\)".*/\1/p' "$_copy")" \
    "self_update does not touch the script after a bad download"

# Updating through a symlink must replace the target and keep the link.
cp ../ani-id-cli-v1 "$_copy"
printf '#!/bin/sh\n# ani-id-cli - test release\nversion_number="9.9.9"\n# otakudesu\n:\n' >"$_remote"
ln -s "$_copy" "$_tmp_update/link"
self_update "$_tmp_update/link" >/dev/null 2>&1
assert_eq "9.9.9" \
    "$(sed -n 's/^version_number="\([^"]*\)".*/\1/p' "$_copy")" \
    "self_update follows a symlink and replaces the target"
assert_eq "0" "$( [ -L "$_tmp_update/link" ]; echo $?)" \
    "self_update keeps the symlink in place"

rm -rf "$_tmp_update"
