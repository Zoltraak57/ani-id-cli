# ani-id-cli-v3 tests: anime-indo.lol parsers and update.
# Sourced last by tests/run.sh, so replacing the earlier CLIs is safe here.
ANI_ID_CLI_LIB=1 . ../ani-id-cli-v3

_fixtures="fixtures"

_parsed_search="$(cat "$_fixtures/animeindo_search.html" | parse_search)"
assert_eq "$(printf '/anime/naruto/\tNaruto\n/anime/kimi-no-na-wa/\tKimi no Na wa & Movie')" \
    "$_parsed_search" "v3 parse_search returns anime links and decoded titles"

_parsed_eps="$(cat "$_fixtures/animeindo_anime.html" | parse_episodes)"
assert_eq "$(printf '0\t/one-piece-episode-000/\n1\t/one-piece-episode-001/\n1004.5\t/one-piece-episode-1004-5/\n2\t/one-piece-movie-1/')" \
    "$_parsed_eps" "v3 parse_episodes normalizes numbers and ignores links outside the list"

_episode_maps="$_parsed_eps"
assert_eq "/one-piece-episode-001/" "$(episode_urls 1)" "v3 episode_urls finds an episode"
assert_eq "/one-piece-episode-1004-5/" "$(episode_urls 1004.5)" "v3 episode_urls keeps decimal specials"
assert_eq "" "$(episode_urls 9)" "v3 episode_urls returns nothing for an unknown episode"

assert_eq "$(printf 'https://play.xtwap.top/cepat2.php?url=XYZ%%2B1%%3D%%3D\nhttps://play.xtwap.top/btube3.php?url=AAA&x=1\nhttps://gdplayer.to/embed/?ABC,def')" \
    "$(cat "$_fixtures/animeindo_episode.html" | parse_mirrors)" \
    "v3 parse_mirrors prefers the HLS player and decodes entities"

assert_eq "https://hls.xtwap.top/video/data2/abc/def/index.m3u8" \
    "$(cat "$_fixtures/animeindo_cepat.html" | parse_m3u8)" \
    "v3 parse_m3u8 reads the JWPlayer file URL"
assert_eq "https://rr1---sn-abc.googlevideo.com/videoplayback?expire=1&itag=18&mime=video%2Fmp4" \
    "$(cat "$_fixtures/animeindo_btube.html" | parse_mp4)" \
    "v3 parse_mp4 reads the source tag and decodes entities"

assert_eq "$(printf '480\t480p/index.m3u8\n720\t720p/index.m3u8\n1080\t1080p/index.m3u8')" \
    "$(cat "$_fixtures/animeindo_master.m3u8" | parse_hls_variants)" \
    "v3 parse_hls_variants reads heights and paths from a CRLF master"

_master_base="https://hls.xtwap.top/video/data2/abc/def"
_master_url="$_master_base/index.m3u8"
_master="$_master_url"
assert_eq "$_master_base/720p/index.m3u8" "$(hls_child_url 720p/index.m3u8)" \
    "v3 hls_child_url resolves a relative playlist path"
assert_eq "https://hls.xtwap.top/other/720p/index.m3u8" \
    "$(hls_child_url /other/720p/index.m3u8)" \
    "v3 hls_child_url resolves an absolute path"

# Swap the network calls for fixtures so quality selection stays offline.
fetch() { cat "$_fixtures/animeindo_master.m3u8"; }
video_ok() { return 0; }
assert_eq "$_master_base/720p/index.m3u8" "$(hls_at_quality "$_master_url" 720p)" \
    "v3 hls_at_quality picks the requested variant"
assert_eq "$_master_base/480p/index.m3u8" "$(hls_at_quality "$_master_url" 480p)" \
    "v3 hls_at_quality picks a lower variant"
assert_eq "$_master_url" "$(hls_at_quality "$_master_url" best)" \
    "v3 hls_at_quality keeps the master for best"
assert_eq "$_master_url" "$(hls_at_quality "$_master_url" 360p 2>/dev/null)" \
    "v3 hls_at_quality falls back to the master when the variant is missing"

fetch() { cat "$_fixtures/animeindo_media.m3u8"; }
assert_eq "$_master_url" "$(hls_at_quality "$_master_url" 720p)" \
    "v3 hls_at_quality leaves a single-quality playlist alone"

# v3 self-update
assert_eq "0" "$(version_gt 3.0.0 2.9.9; echo $?)" \
    "v3 version_gt accepts a newer version"
assert_eq "1" "$(version_gt 3.0.0 3.0.0; echo $?)" \
    "v3 version_gt rejects an equal version"

_tmp_v3_update="$(mktemp -d 2>/dev/null || mktemp -d -t ani-id-v3-update)"
_copy_v3="$_tmp_v3_update/ani-id-cli-v3"
_remote_v3="$_tmp_v3_update/remote.sh"

cp ../ani-id-cli-v3 "$_copy_v3"
chmod 755 "$_copy_v3"
printf '#!/bin/sh\n# ani-id-cli-v3 - test release\nversion_number="9.9.9"\n# anime-indo\n:\n' >"$_remote_v3"

update_url="file://$_remote_v3"
_out_v3="$(self_update "$_copy_v3" 2>&1)"
assert_contains "Updated ani-id-cli-v3: $version_number -> 9.9.9" "$_out_v3" \
    "v3 self_update installs a newer release"
assert_eq "9.9.9" "$(sed -n 's/^version_number="\([^"]*\)".*/\1/p' "$_copy_v3")" \
    "v3 self_update replaces the script"

# A file that is not v3 is rejected even if it is a valid shell script.
printf '#!/bin/sh\n# ani-id-cli-v2 - not v3\nversion_number="9.9.9"\n# nimegami\n:\n' >"$_remote_v3"
assert_eq "1" "$( (self_update "$_copy_v3") >/dev/null 2>&1; echo $?)" \
    "v3 self_update rejects the wrong script"

rm -rf "$_tmp_v3_update"
