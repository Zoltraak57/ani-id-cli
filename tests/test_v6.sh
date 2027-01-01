# ani-id-cli-v6 tests: sokuja.uk parsers, mirror selection and update.
ANI_ID_CLI_LIB=1 . ../ani-id-cli-v6

_fixtures="fixtures"

assert_eq "6.0.0" "$version_number" "v6 version is 6.0.0"
assert_eq "https://x7.sokuja.uk" "$base_url" "v6 defaults to sokuja base URL"

_parsed_search="$(cat "$_fixtures/sokuja_search.json" | parse_search)"
assert_eq "$(printf '/anime/black-clover-season-2-subtitle-indonesia/\tBlack Clover Season 2\n/anime/kaguya-sama-love-is-war/\tKaguya-sama: Love is War "Ultra Romantic"\n/anime/frieren/\tSousou no Frieren & Beyond')" \
    "$_parsed_search" "v6 parse_search returns anime paths and unescaped titles"

_fake_search_log="$(mktemp 2>/dev/null || mktemp -t ani-id-v6-search)"
cat >"$_fixtures/../fake-search-curl" <<EOF
#!/bin/sh
printf '%s\n' "\$*" >>"$_fake_search_log"
cat "$PWD/$_fixtures/sokuja_search.json"
EOF
chmod 755 "$_fixtures/../fake-search-curl"
_saved_curl="$curl_exe"
curl_exe="$PWD/$_fixtures/../fake-search-curl"
search "black clover" >/dev/null
curl_exe="$_saved_curl"
assert_contains "/api/search/" "$(cat "$_fake_search_log")" "v6 search uses the sokuja search API"
assert_contains "q=black clover" "$(cat "$_fake_search_log")" "v6 search sends the query"
assert_contains "limit=20" "$(cat "$_fake_search_log")" "v6 search caps results at 20"
rm -f "$_fake_search_log" "$_fixtures/../fake-search-curl"

_parsed_eps="$(cat "$_fixtures/sokuja_anime.html" | parse_episodes)"
assert_eq "$(printf '1\t/black-clover-season-2-episode-1-subtitle-indonesia/\n3\t/black-clover-season-2-episode-3-subtitle-indonesia/\n10\t/black-clover-season-2-episode-10-subtitle-indonesia/')" \
    "$_parsed_eps" "v6 parse_episodes unescapes RSC, sorts numerically, dedupes, skips episode 0"
_episode_maps="$_parsed_eps"
assert_eq "/black-clover-season-2-episode-3-subtitle-indonesia/" "$(episode_urls 3)" \
    "v6 episode_urls finds an episode path"
assert_eq "" "$(episode_urls 9)" "v6 episode_urls returns nothing for an unknown episode"
