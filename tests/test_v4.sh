# ani-id-cli-v4 tests: mirainime.com parsers, stream selection and update.
# Sourced last by tests/run.sh, so replacing the earlier CLIs is safe here.
ANI_ID_CLI_LIB=1 . ../ani-id-cli-v4

_fixtures="fixtures"

_parsed_search="$(cat "$_fixtures/mirainime_search.json" | parse_search)"
assert_eq "$(printf '/anime/naruto\tNaruto\n/anime/naruto-shippuuden\tNaruto: Shippuuden\n/anime/kaguya-sama-love-is-war\tKaguya-sama: Love is War "Ultra Romantic"')" \
    "$_parsed_search" "v4 parse_search returns anime paths and unescaped titles"

_parsed_eps="$(cat "$_fixtures/mirainime_anime.html" | parse_episodes black-clover-s2-sub-indo)"
assert_eq "$(printf '1\t/anime/black-clover-s2-sub-indo/episode/1\n2\t/anime/black-clover-s2-sub-indo/episode/2\n3\t/anime/black-clover-s2-sub-indo/episode/3\n4\t/anime/black-clover-s2-sub-indo/episode/4\n10\t/anime/black-clover-s2-sub-indo/episode/10')" \
    "$_parsed_eps" "v4 parse_episodes sorts numerically and ignores other anime"

assert_eq "$(printf '52\t/anime/one-piece/episode/52\n53\t/anime/one-piece/episode/53\n54\t/anime/one-piece/episode/54')" \
    "$(cat "$_fixtures/mirainime_episodes_page.json" | parse_episodes one-piece)" \
    "v4 parse_episodes reads escaped episode links from the paginated JSON"

_episode_maps="$_parsed_eps"
assert_eq "/anime/black-clover-s2-sub-indo/episode/4" "$(episode_urls 4)" \
    "v4 episode_urls finds an episode"
assert_eq "" "$(episode_urls 9)" \
    "v4 episode_urls returns nothing for an unknown episode"

assert_eq "black-clover-s2-sub-indo" \
    "$(episode_slug 'https://mirainime.com/anime/black-clover-s2-sub-indo/episode/1')" \
    "v4 episode_slug reads the slug from an episode URL"
assert_eq "1180" \
    "$(episode_number 'https://mirainime.com/anime/one-piece/episode/1180')" \
    "v4 episode_number reads the episode number"

assert_eq "https://mirainime.com/anime/black-clover-s2-sub-indo/episode/1/json?embed=1" \
    "$(cat "$_fixtures/mirainime_embed.html" | parse_json_url)" \
    "v4 parse_json_url reads and unescapes the stream endpoint"
assert_eq "1796779788.InLsxRFWOool8keM" \
    "$(cat "$_fixtures/mirainime_embed.html" | parse_stream_token)" \
    "v4 parse_stream_token reads the per-episode token"

assert_eq "https://hls.suzune.my.id/file/animeindo/black-clover-s2/hls/EP-1/EP-1.m3u8" \
    "$(cat "$_fixtures/mirainime_stream.json" | parse_hls_url)" \
    "v4 parse_hls_url reads the HLS playlist"

_expected_sources="$(printf '720\thttps://s2.erisboreas.my.id/black-clover-s2/EP-01-720p.mp4?file=AAA&mac=1\n720\thttps://mirror.ichinose.my.id/black-clover-s2/EP-01-720p.mp4?file=BBB&mac=2\n480\thttps://b2.suzune.web.id/black-clover-s2/EP-01-480p.mp4?file=CCC&mac=3\n480\thttps://mirror.ichinose.my.id/black-clover-s2/EP-01-480p.mp4?file=DDD&mac=4\n360\thttps://b2.suzune.web.id/black-clover-s2/EP-01-360p.mp4?file=EEE&mac=5')"
assert_eq "$_expected_sources" \
    "$(cat "$_fixtures/mirainime_stream.json" | parse_gdrive_sources)" \
    "v4 parse_gdrive_sources keeps primary mirrors and alternates in order"

assert_eq "720" "$(cat "$_fixtures/mirainime_stream.json" | parse_gdrive_sources | gdrive_height 1080)" \
    "v4 gdrive_height caps at the highest available resolution"
assert_eq "480" "$(cat "$_fixtures/mirainime_stream.json" | parse_gdrive_sources | gdrive_height 600)" \
    "v4 gdrive_height falls back to the nearest lower resolution"
assert_eq "360" "$(cat "$_fixtures/mirainime_stream.json" | parse_gdrive_sources | gdrive_height 360)" \
    "v4 gdrive_height keeps an exact resolution"

# Fail the primary 720p mirror so the alternate has to be used.
video_ok() {
    case "$1" in
        *file=AAA*) return 1 ;;
        *) return 0 ;;
    esac
}
assert_eq "https://mirror.ichinose.my.id/black-clover-s2/EP-01-720p.mp4?file=BBB&mac=2" \
    "$(try_gdrive 720 "$_expected_sources")" \
    "v4 try_gdrive falls back to an alternate mirror"
assert_eq "" "$(try_gdrive 1080 "$_expected_sources")" \
    "v4 try_gdrive returns nothing when a resolution is absent"

# v4 self-update
assert_eq "0" "$(version_gt 4.0.0 3.9.9; echo $?)" \
    "v4 version_gt accepts a newer version"
assert_eq "1" "$(version_gt 4.0.0 4.0.0; echo $?)" \
    "v4 version_gt rejects an equal version"

_tmp_v4_update="$(mktemp -d 2>/dev/null || mktemp -d -t ani-id-v4-update)"
_copy_v4="$_tmp_v4_update/ani-id-cli-v4"
_remote_v4="$_tmp_v4_update/remote.sh"

cp ../ani-id-cli-v4 "$_copy_v4"
chmod 755 "$_copy_v4"
printf '#!/bin/sh\n# ani-id-cli-v4 - test release\nversion_number="9.9.9"\n# mirainime\n:\n' >"$_remote_v4"

update_url="file://$_remote_v4"
_out_v4="$(self_update "$_copy_v4" 2>&1)"
assert_contains "Updated ani-id-cli-v4: $version_number -> 9.9.9" "$_out_v4" \
    "v4 self_update installs a newer release"
assert_eq "9.9.9" "$(sed -n 's/^version_number="\([^"]*\)".*/\1/p' "$_copy_v4")" \
    "v4 self_update replaces the script"

# A file that is not v4 is rejected even if it is a valid shell script.
printf '#!/bin/sh\n# ani-id-cli-v3 - not v4\nversion_number="9.9.9"\n# anime-indo\n:\n' >"$_remote_v4"
assert_eq "1" "$( (self_update "$_copy_v4") >/dev/null 2>&1; echo $?)" \
    "v4 self_update rejects the wrong script"

rm -rf "$_tmp_v4_update"
