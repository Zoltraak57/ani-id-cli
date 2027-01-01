#!/bin/sh
# ani-id-cli installer — choose a source version; v1 (otakudesu.show) is recommended.
# POSIX sh. No sudo, no system-wide install, no shell rc edits.
set -eu

version=""
prefix=""
lang=""
assume_yes=0
check_deps=1
want_list=0
want_help=0
want_interactive=0
unknown=""

default_url="${ANI_ID_INSTALL_URL:-https://raw.githubusercontent.com/Zoltraak57/ani-id-cli/main}"
config_home="${XDG_CONFIG_HOME:-${HOME:-}/.config}"
config_file="${ANI_ID_CONFIG:-$config_home/ani-id-cli/default}"

t() {
    case "$lang:$1" in
        en:help_usage) printf '%s' 'Usage: sh install.sh [options]' ;;
        id:help_usage) printf '%s' 'Pemakaian: sh install.sh [opsi]' ;;
        en:help_version) printf '%s' '  --version v1|v2|v3|v4|v6|all  Source to install (default: v1, recommended)' ;;
        id:help_version) printf '%s' '  --version v1|v2|v3|v4|v6|all  Sumber yang dipasang (default: v1, rekomendasi)' ;;
        en:help_prefix) printf '%s' '  --prefix DIR              Install directory (default: ~/.local/bin)' ;;
        id:help_prefix) printf '%s' '  --prefix DIR              Folder instalasi (default: ~/.local/bin)' ;;
        en:help_lang) printf '%s' '  --lang en|id              Installer language (default: from locale)' ;;
        id:help_lang) printf '%s' '  --lang en|id              Bahasa installer (default: dari locale)' ;;
        en:help_yes) printf '%s' '  --yes                     Skip the menu and confirmation' ;;
        id:help_yes) printf '%s' '  --yes                     Lewati menu dan konfirmasi' ;;
        en:help_nodeps) printf '%s' '  --no-deps                 Skip dependency checks' ;;
        id:help_nodeps) printf '%s' '  --no-deps                 Lewati pemeriksaan dependensi' ;;
        en:help_list) printf '%s' '  --list                    List the available sources' ;;
        id:help_list) printf '%s' '  --list                    Tampilkan sumber yang tersedia' ;;
        en:help_interactive) printf '%s' '  --interactive             Force the menu (used by tests and pipes)' ;;
        id:help_interactive) printf '%s' '  --interactive             Paksa menu (untuk tes dan pipe)' ;;
        en:help_help) printf '%s' '  -h, --help                Show this help' ;;
        id:help_help) printf '%s' '  -h, --help                Tampilkan bantuan ini' ;;
        en:list_recommended) printf '%s' '(Recommended)' ;;
        id:list_recommended) printf '%s' '(Rekomendasi)' ;;
        en:menu_title) printf '%s' 'Select a source to install:' ;;
        id:menu_title) printf '%s' 'Pilih sumber yang ingin dipasang:' ;;
        en:menu_pick) printf '%s' 'Choice [1]: ' ;;
        id:menu_pick) printf '%s' 'Pilihan [1]: ' ;;
        en:menu_invalid) printf '%s' 'Invalid choice.' ;;
        id:menu_invalid) printf '%s' 'Pilihan tidak valid.' ;;
        en:menu_all) printf '%s' 'all sources (v1-v4, v6)' ;;
        id:menu_all) printf '%s' 'semua sumber (v1-v4, v6)' ;;
        en:confirm_install) printf '%s' 'Install' ;;
        id:confirm_install) printf '%s' 'Pasang' ;;
        en:confirm_to) printf '%s' 'to' ;;
        id:confirm_to) printf '%s' 'ke' ;;
        en:cancelled) printf '%s' 'Cancelled.' ;;
        id:cancelled) printf '%s' 'Dibatalkan.' ;;
        en:err_unknown) printf '%s' 'Unknown option' ;;
        id:err_unknown) printf '%s' 'Opsi tidak dikenal' ;;
        en:err_lang) printf '%s' '--lang must be en or id' ;;
        id:err_lang) printf '%s' '--lang harus en atau id' ;;
        en:err_version) printf '%s' 'Unknown version' ;;
        id:err_version) printf '%s' 'Versi tidak dikenal' ;;
        en:err_no_source) printf '%s' 'Source files are not next to install.sh. Run it from the repository checkout.' ;;
        id:err_no_source) printf '%s' 'File sumber tidak ada di samping install.sh. Jalankan dari folder repo.' ;;
        en:err_download) printf '%s' 'Could not download' ;;
        id:err_download) printf '%s' 'Gagal mengunduh' ;;
        en:err_temp) printf '%s' 'Could not create a temporary folder' ;;
        id:err_temp) printf '%s' 'Gagal membuat folder sementara' ;;
        en:dep_missing) printf '%s' 'Missing dependency:' ;;
        id:dep_missing) printf '%s' 'Dependensi belum ada:' ;;
        en:dep_optional) printf '%s' 'Optional tool:' ;;
        id:dep_optional) printf '%s' 'Alat opsional:' ;;
        en:dep_hint) printf '%s' 'Install it with your package manager.' ;;
        id:dep_hint) printf '%s' 'Pasang dengan package manager kamu.' ;;
        en:err_install) printf '%s' 'Could not install' ;;
        id:err_install) printf '%s' 'Gagal memasang' ;;
        en:err_verify) printf '%s' 'Installed script failed its version check' ;;
        id:err_verify) printf '%s' 'Skrip terpasang gagal dicek versinya' ;;
        en:installed) printf '%s' 'Installed:' ;;
        id:installed) printf '%s' 'Terpasang:' ;;
        en:default_source) printf '%s' 'Default source:' ;;
        id:default_source) printf '%s' 'Sumber default:' ;;
        en:done) printf '%s' 'Done. Run:' ;;
        id:done) printf '%s' 'Selesai. Jalankan:' ;;
        en:warn_config) printf '%s' 'Could not write the default-source config; set ANI_ID_DEFAULT manually.' ;;
        id:warn_config) printf '%s' 'Gagal menulis config sumber default; set ANI_ID_DEFAULT secara manual.' ;;
        en:path_warning) printf '%s' 'is not in PATH. Add this to your shell config:' ;;
        id:path_warning) printf '%s' 'belum ada di PATH. Tambahkan ini ke config shell:' ;;
        *) printf '%s' "$1" ;;
    esac
}

usage() {
    printf '%s\n\n' "$(t help_usage)"
    printf '%s\n' "$(t help_version)"
    printf '%s\n' "$(t help_prefix)"
    printf '%s\n' "$(t help_lang)"
    printf '%s\n' "$(t help_yes)"
    printf '%s\n' "$(t help_nodeps)"
    printf '%s\n' "$(t help_list)"
    printf '%s\n' "$(t help_interactive)"
    printf '%s\n' "$(t help_help)"
}

list_sources() {
    printf 'v1  otakudesu.show   %s\n' "$(t list_recommended)"
    printf 'v2  nimegami.id\n'
    printf 'v3  anime-indo.lol\n'
    printf 'v4  mirainime.com\n'
    printf 'v6  sokuja.uk\n'
}

ask() {
    _ask_prompt="$1"
    _ask_default="$2"
    printf '%s' "$_ask_prompt" >&2
    IFS= read -r _ask_answer || _ask_answer=""
    [ -z "$_ask_answer" ] && _ask_answer="$_ask_default"
    printf '%s' "$_ask_answer"
}

choose_version() {
    printf '%s\n\n' "$(t menu_title)" >&2
    printf '  1) v1 - otakudesu.show   %s\n' "$(t list_recommended)" >&2
    printf '  2) v2 - nimegami.id\n' >&2
    printf '  3) v3 - anime-indo.lol\n' >&2
    printf '  4) v4 - mirainime.com\n' >&2
    printf '  5) v6 - sokuja.uk\n' >&2
    printf '  6) %s\n\n' "$(t menu_all)" >&2
    _choice="$(ask "$(t menu_pick)" 1)"
    case "$_choice" in
        1 | v1) version=v1 ;;
        2 | v2) version=v2 ;;
        3 | v3) version=v3 ;;
        4 | v4) version=v4 ;;
        5 | v6) version=v6 ;;
        6 | all) version=all ;;
        *)
            printf '%s\n' "$(t menu_invalid)" >&2
            choose_version
            ;;
    esac
}

dep_hint() {
    _dep_name="$1"
    if command -v apt-get >/dev/null 2>&1; then
        printf '  sudo apt install %s\n' "$_dep_name" >&2
    elif command -v pacman >/dev/null 2>&1; then
        printf '  sudo pacman -S %s\n' "$_dep_name" >&2
    elif command -v dnf >/dev/null 2>&1; then
        printf '  sudo dnf install %s\n' "$_dep_name" >&2
    elif command -v brew >/dev/null 2>&1; then
        printf '  brew install %s\n' "$_dep_name" >&2
    elif command -v pkg >/dev/null 2>&1; then
        printf '  pkg install %s\n' "$_dep_name" >&2
    else
        printf '  %s %s\n' "$(t dep_hint)" "$_dep_name" >&2
    fi
}

check_deps() {
    if ! command -v curl >/dev/null 2>&1; then
        printf '%s curl\n' "$(t dep_missing)" >&2
        dep_hint curl
    fi
    if ! command -v fzf >/dev/null 2>&1 &&
        ! command -v rofi >/dev/null 2>&1 &&
        ! command -v dmenu >/dev/null 2>&1; then
        printf '%s fzf (or rofi/dmenu)\n' "$(t dep_missing)" >&2
        dep_hint fzf
    fi
    case "${PREFIX:-}" in
        /data/data/com.termux/*) ;;
        *)
            if ! command -v mpv >/dev/null 2>&1 &&
                ! command -v vlc >/dev/null 2>&1; then
                printf '%s mpv (or vlc)\n' "$(t dep_missing)" >&2
                dep_hint mpv
            fi
            ;;
    esac
    if ! command -v yt-dlp >/dev/null 2>&1; then
        printf '%s yt-dlp\n' "$(t dep_optional)" >&2
        dep_hint yt-dlp
    fi
    return 0
}

while [ $# -gt 0 ]; do
    case "$1" in
        --version)
            if [ $# -lt 2 ]; then
                unknown="$1"
                break
            fi
            version="$2"
            shift 2
            ;;
        --version=*) version="${1#*=}" ; shift ;;
        --prefix)
            if [ $# -lt 2 ]; then
                unknown="$1"
                break
            fi
            prefix="$2"
            shift 2
            ;;
        --prefix=*) prefix="${1#*=}" ; shift ;;
        --lang)
            if [ $# -lt 2 ]; then
                unknown="$1"
                break
            fi
            lang="$2"
            shift 2
            ;;
        --lang=*) lang="${1#*=}" ; shift ;;
        --yes) assume_yes=1 ; shift ;;
        --no-deps) check_deps=0 ; shift ;;
        --list) want_list=1 ; shift ;;
        --interactive) want_interactive=1 ; shift ;;
        -h | --help) want_help=1 ; shift ;;
        --) shift ; break ;;
        *) unknown="$1" ; break ;;
    esac
done

if [ -z "$lang" ]; then
    _locale="${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}"
    case "$_locale" in
        id* | ID*) lang=id ;;
        *) lang=en ;;
    esac
else
    case "$lang" in
        en | id) ;;
        *)
            printf 'install.sh: --lang must be en or id\n' >&2
            exit 1
            ;;
    esac
fi

if [ -n "$unknown" ]; then
    printf '%s: %s\n' "$(t err_unknown)" "$unknown" >&2
    usage >&2
    exit 1
fi

if [ "$want_help" = 1 ]; then
    usage
    exit 0
fi

if [ "$want_list" = 1 ]; then
    list_sources
    exit 0
fi

interactive=0
if [ "$assume_yes" = 0 ]; then
    if [ "$want_interactive" = 1 ]; then
        interactive=1
    elif [ -t 0 ]; then
        interactive=1
    fi
fi

if [ -z "$version" ] && [ "$interactive" = 1 ]; then
    choose_version
fi

if [ -z "$version" ]; then
    version=v1
else
    case "$version" in
        1 | v1) version=v1 ;;
        2 | v2) version=v2 ;;
        3 | v3) version=v3 ;;
        4 | v4) version=v4 ;;
        6 | v6) version=v6 ;;
        all) ;;
        *)
            printf '%s: %s\n' "$(t err_version)" "$version" >&2
            exit 1
            ;;
    esac
fi

if [ -z "$prefix" ]; then
    case "${PREFIX:-}" in
        /data/data/com.termux/*) prefix="$PREFIX/bin" ;;
        *) prefix="${HOME:-}/.local/bin" ;;
    esac
fi
case "$prefix" in
    "~") prefix="${HOME:-}" ;;
    "~/"*) prefix="${HOME:-}/${prefix#~/}" ;;
esac
if [ -z "$prefix" ]; then
    printf '%s\n' "$(t err_install)" >&2
    exit 1
fi

case "$version" in
    all)
        files="ani-id-cli ani-id-cli-v1 ani-id-cli-v2 ani-id-cli-v3 ani-id-cli-v4 ani-id-cli-v6"
        versions="v1 v2 v3 v4 v6"
        default_write=v1
        ;;
    *)
        files="ani-id-cli ani-id-cli-$version"
        versions="$version"
        default_write="$version"
        ;;
esac

_tmp_src=""
cleanup() {
    if [ -n "$_tmp_src" ]; then
        rm -rf "$_tmp_src"
    fi
    return 0
}
trap cleanup EXIT HUP INT TERM

src_dir=""
if [ -f "$0" ]; then
    _dir="$(CDPATH= cd -- "$(dirname -- "$0")" 2>/dev/null && pwd)" || _dir=""
    if [ -n "$_dir" ] && [ -f "$_dir/ani-id-cli" ] && [ -f "$_dir/ani-id-cli-v1" ]; then
        src_dir="$_dir"
    fi
fi

if [ -z "$src_dir" ]; then
    if ! command -v curl >/dev/null 2>&1; then
        printf '%s curl\n' "$(t dep_missing)" >&2
        exit 1
    fi
    _tmp_src="$(mktemp -d 2>/dev/null || mktemp -d -t ani-id-install-src)" || {
        printf '%s\n' "$(t err_temp)" >&2
        exit 1
    }
    for _file in $files; do
        if ! curl -fsSL "$default_url/$_file" -o "$_tmp_src/$_file" 2>/dev/null; then
            printf '%s: %s\n' "$(t err_download)" "$_file" >&2
            exit 1
        fi
        if ! sh -n "$_tmp_src/$_file" 2>/dev/null ||
            ! grep -q 'ani-id-cli' "$_tmp_src/$_file"; then
            printf '%s: %s\n' "$(t err_download)" "$_file" >&2
            exit 1
        fi
    done
    src_dir="$_tmp_src"
fi

if [ "$check_deps" = 1 ]; then
    check_deps
fi

if [ "$interactive" = 1 ] && [ "$assume_yes" = 0 ]; then
    _confirm_prompt="$(printf '%s %s %s %s? [Y/n]: ' \
        "$(t confirm_install)" "$version" "$(t confirm_to)" "$prefix")"
    _confirm="$(ask "$_confirm_prompt" y)"
    case "$_confirm" in
        n | N | no | NO | tidak | Tidak)
            printf '%s\n' "$(t cancelled)" >&2
            exit 0
            ;;
    esac
fi

mkdir -p "$prefix" || exit 1
for _file in $files; do
    if command -v install >/dev/null 2>&1; then
        install -m 755 "$src_dir/$_file" "$prefix/$_file" ||
            { printf '%s: %s\n' "$(t err_install)" "$_file" >&2; exit 1; }
    else
        cp "$src_dir/$_file" "$prefix/$_file" &&
            chmod 755 "$prefix/$_file" ||
            { printf '%s: %s\n' "$(t err_install)" "$_file" >&2; exit 1; }
    fi
    printf '%s %s\n' "$(t installed)" "$prefix/$_file"
done

if mkdir -p "$(dirname "$config_file")" 2>/dev/null &&
    printf '%s\n' "$default_write" >"$config_file" 2>/dev/null; then
    :
else
    printf '%s\n' "$(t warn_config)" >&2
fi

for _v in $versions; do
    _got="$(ANI_ID_CLI_LIB=0 "$prefix/ani-id-cli-$_v" --version 2>/dev/null)" || _got=""
    if [ -z "$_got" ]; then
        printf '%s: %s\n' "$(t err_verify)" "ani-id-cli-$_v" >&2
        exit 1
    fi
done
_got="$(ANI_ID_CLI_LIB=0 "$prefix/ani-id-cli" --version 2>/dev/null)" || _got=""
if [ -z "$_got" ]; then
    printf '%s: %s\n' "$(t err_verify)" "ani-id-cli" >&2
    exit 1
fi

printf '%s %s\n' "$(t default_source)" "$default_write"
case ":${PATH:-}:" in
    *":$prefix:"*) ;;
    *)
        printf '%s %s\n' "$prefix" "$(t path_warning)" >&2
        printf '  export PATH="%s:$PATH"\n' "$prefix" >&2
        ;;
esac
printf '%s ani-id-cli "one piece"\n' "$(t done)"
