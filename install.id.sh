#!/bin/sh
# Indonesian entry point for the ani-id-cli installer.
# From a checkout this runs install.sh --lang id; the download fallback
# arrives with the rest of the installer work.
set -eu

_dir=""
if [ -f "$0" ]; then
    _dir="$(CDPATH= cd -- "$(dirname -- "$0")" 2>/dev/null && pwd)" || _dir=""
fi

if [ -n "$_dir" ] && [ -f "$_dir/install.sh" ]; then
    exec sh "$_dir/install.sh" --lang id "$@"
fi

printf '%s\n' 'install.id.sh: install.sh tidak ditemukan di samping skrip ini.' >&2
exit 1
