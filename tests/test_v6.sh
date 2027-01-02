# ani-id-cli-v6 tests: sokuja.uk parsers, mirror selection and update.
ANI_ID_CLI_LIB=1 . ../ani-id-cli-v6

_fixtures="fixtures"

assert_eq "6.0.0" "$version_number" "v6 version is 6.0.0"
assert_eq "https://x7.sokuja.uk" "$base_url" "v6 defaults to sokuja base URL"

_parsed_search="$(cat "$_fixtures/sokuja_search.json" | parse_search)"
assert_eq "$(printf '/anime/black-clover-season-2-subtitle-indonesia/\tBlack Clover Season 2\n/anime/kaguya-sama-love-is-war/\tKaguya-sama: Love is War "Ultra Romantic"\n/anime/frieren/\tSousou no Frieren & Beyond')" \
    "$_parsed_search" "v6 parse_search returns anime paths and unescaped titles"

_tmp_search="$(mktemp -d 2>/dev/null || mktemp -d -t ani-id-v6-search)"
_fake_search_curl="$_tmp_search/fake-curl"
_fake_search_log="$_tmp_search/curl.log"
cat >"$_fake_search_curl" <<EOF
#!/bin/sh
printf '%s\n' "\$*" >>"$_fake_search_log"
cat "$PWD/$_fixtures/sokuja_search.json"
EOF
chmod 755 "$_fake_search_curl"
_saved_curl="$curl_exe"
curl_exe="$_fake_search_curl"
search "black clover" >/dev/null
curl_exe="$_saved_curl"
assert_contains "/api/search/" "$(cat "$_fake_search_log")" "v6 search uses the sokuja search API"
assert_contains "q=black clover" "$(cat "$_fake_search_log")" "v6 search sends the query"
assert_contains "limit=20" "$(cat "$_fake_search_log")" "v6 search caps results at 20"
rm -rf "$_tmp_search"

assert_eq "$(printf '/anime/one/\tOne\n/anime/two/\tTwo "Q"')" \
    "$(printf '{"results": [ {"slug": "one", "title": "One"}, {"slug": "two", "title": "Two \\"Q\\""} ]}' | parse_search)" \
    "v6 parse_search accepts spaced JSON records"

_parsed_eps="$(cat "$_fixtures/sokuja_anime.html" | parse_episodes)"
assert_eq "$(printf '1\t/black-clover-season-2-episode-1-subtitle-indonesia/\n3\t/black-clover-season-2-episode-3-subtitle-indonesia/\n10\t/black-clover-season-2-episode-10-subtitle-indonesia/')" \
    "$_parsed_eps" "v6 parse_episodes unescapes RSC, sorts numerically, dedupes, skips episode 0"
_episode_maps="$_parsed_eps"
assert_eq "/black-clover-season-2-episode-3-subtitle-indonesia/" "$(episode_urls 3)" \
    "v6 episode_urls finds an episode path"
assert_eq "" "$(episode_urls 9)" "v6 episode_urls returns nothing for an unknown episode"

_parsed_chunks="$(parse_episodes <<'EOF'
<script>self.__next_f.push([1,"66:{\"episodes\":[{\"slug\":\"ep-1\",\"title\":\"Ep },{\",\"episodeNumber\":1},{\"slug\":\"ep-2\",\"episodeNumber\":2}],\"featured\":{\"slug\":\"wrong\",\"episodeNumber\":8}}"])</script><script>self.__next_f.push([1,"67:{\"slug\":\"other-ep\",\"episodeNumber\":9}"])</script>
EOF
)"
assert_eq "$(printf '1\t/ep-1/\n2\t/ep-2/')" "$_parsed_chunks" \
    "v6 parse_episodes limits parsing to the episodes array"

assert_eq "10951" "$(cat "$_fixtures/sokuja_episode.html" | parse_episode_id)" \
    "v6 parse_episode_id reads episodeId from RSC"
assert_eq "10951" "$(printf '<script>{\\"episodeId\\": 10951}</script>' | parse_episode_id)" \
    "v6 parse_episode_id accepts spaced JSON"

_mirrors="$(cat "$_fixtures/sokuja_mirrors.json" | parse_mirrors)"
assert_eq "$(printf '480\thttps://storages.sokuja.uk/2026-fall/clover-s2/ep3-480p.mp4\n720\thttps://storages.sokuja.uk/2026-fall/clover-s2/ep3-720p.mp4\n1080\thttps://storages.sokuja.uk/2026-fall/clover-s2/ep3-1080p.mp4')" \
    "$_mirrors" "v6 parse_mirrors reads mp4 mirrors and heights"
assert_eq "1080" "$(printf '%s\n' "$_mirrors" | pick_height 9999)" \
    "v6 pick_height picks highest for best"
assert_eq "480" "$(printf '%s\n' "$_mirrors" | pick_height 600)" \
    "v6 pick_height falls back to nearest lower"
assert_eq "1080" "$(printf '%s\n' "$_mirrors" | pick_height 360)" \
    "v6 pick_height falls back to highest when nothing lower"
assert_eq "$(printf '720\thttps://h.example/ep.mp4')" \
    "$(printf '{"mirrors": [ {"embedType": "mp4", "embedUrl": "https://h.example/ep.mp4", "quality": "720p"} ], "videoHostFallbackGroups": null}' | parse_mirrors)" \
    "v6 parse_mirrors accepts spaced JSON"

_host_groups="$(cat "$_fixtures/sokuja_mirrors.json" | parse_host_groups)"
assert_eq "$(printf 'ww.opqrstuvwxyz.uk\nyoutube.jantan.net\nstorages.sokuja.id')" \
    "$(host_fallbacks storages.sokuja.uk)" "v6 host_fallbacks lists other hosts in group"
assert_eq "global.gyebcnc.uk" "$(host_fallbacks global.nontony.uk)" \
    "v6 host_fallbacks works for second group"
assert_eq "" "$(host_fallbacks unknown.example)" \
    "v6 host_fallbacks ignores hosts outside groups"
assert_eq "$(printf 'https://storages.sokuja.uk/2026-fall/clover-s2/ep3-720p.mp4\nhttps://ww.opqrstuvwxyz.uk/2026-fall/clover-s2/ep3-720p.mp4\nhttps://youtube.jantan.net/2026-fall/clover-s2/ep3-720p.mp4\nhttps://storages.sokuja.id/2026-fall/clover-s2/ep3-720p.mp4')" \
    "$(mirror_url_candidates https://storages.sokuja.uk/2026-fall/clover-s2/ep3-720p.mp4)" \
    "v6 mirror_url_candidates swaps host inside the same group"
assert_eq "https://unknown.example/a/b.mp4" \
    "$(mirror_url_candidates https://unknown.example/a/b.mp4)" \
    "v6 mirror_url_candidates keeps unknown host URL only"

_saved_host_groups="$_host_groups"
_host_groups="$(printf '{"videoHostFallbackGroups": [ ["storages.sokuja.uk", "ww.opqrstuvwxyz.uk"], ["global.nontony.uk", "global.gyebcnc.uk"] ]}' | parse_host_groups)"
assert_eq "ww.opqrstuvwxyz.uk" "$(host_fallbacks storages.sokuja.uk)" \
    "v6 parse_host_groups accepts spaced JSON groups"
assert_eq "global.gyebcnc.uk" "$(host_fallbacks global.nontony.uk)" \
    "v6 parse_host_groups keeps spaced groups separate"
assert_eq "" "$(printf '{"videoHostFallbackGroups": null}' | parse_host_groups)" \
    "v6 parse_host_groups tolerates null"
_host_groups="$_saved_host_groups"

_tmp_v6="$(mktemp -d 2>/dev/null || mktemp -d -t ani-id-v6-resolve)"
_fake_curl="$_tmp_v6/fake-curl"
_fake_log="$_tmp_v6/curl.log"
cat >"$_fake_curl" <<EOF
#!/bin/sh
printf '%s\n' "\$*" >>"$_fake_log"
for _a in "\$@"; do _last="\$_a"; done
case "\$_last" in
    *"/api/video-mirrors/"*) cat "$PWD/$_fixtures/sokuja_mirrors.json" ;;
    *) cat "$PWD/$_fixtures/sokuja_episode.html" ;;
esac
EOF
chmod 755 "$_fake_curl"
curl_exe="$_fake_curl"

video_ok() { return 0; }
assert_eq "https://storages.sokuja.uk/2026-fall/clover-s2/ep3-1080p.mp4" \
    "$(resolve_video /black-clover-season-2-episode-3-subtitle-indonesia/ best)" \
    "v6 resolve_video picks best mirror by default"
assert_contains "/api/video-mirrors/?e=10951" "$(cat "$_fake_log")" \
    "v6 resolve_video calls mirrors API with episodeId"

video_ok() { case "$1" in *storages.sokuja.uk*) return 1 ;; *ww.opqrstuvwxyz.uk*) return 0 ;; *) return 1 ;; esac; }
assert_eq "https://ww.opqrstuvwxyz.uk/2026-fall/clover-s2/ep3-1080p.mp4" \
    "$(resolve_video /black-clover-season-2-episode-3-subtitle-indonesia/ best)" \
    "v6 resolve_video falls back to alternate host in same group"

video_ok() { case "$1" in *1080p*) return 1 ;; *) return 0 ;; esac; }
_q_out="$(resolve_video /black-clover-season-2-episode-3-subtitle-indonesia/ 1080p 2>"$_tmp_v6/q.err")"
assert_eq "https://storages.sokuja.uk/2026-fall/clover-s2/ep3-720p.mp4" \
    "$_q_out" "v6 resolve_video falls back to lower height when requested is unavailable"
assert_contains "1080p not available, using 720p" "$(cat "$_tmp_v6/q.err")" \
    "v6 resolve_video warns when requested quality is unavailable"

video_ok() { case "$1" in *720p*) return 1 ;; *) return 0 ;; esac; }
_q2_out="$(resolve_video /black-clover-season-2-episode-3-subtitle-indonesia/ 720p 2>"$_tmp_v6/q2.err")"
assert_eq "https://storages.sokuja.uk/2026-fall/clover-s2/ep3-480p.mp4" \
    "$_q2_out" "v6 resolve_video tries lower heights before higher ones"
assert_contains "720p not available, using 480p" "$(cat "$_tmp_v6/q2.err")" \
    "v6 resolve_video warns for the lower-height fallback"

cat >"$_tmp_v6/empty-curl" <<EOF
#!/bin/sh
cat <<'JSON'
{"mirrors":[],"videoHostFallbackGroups":[]}
JSON
EOF
chmod 755 "$_tmp_v6/empty-curl"
curl_exe="$_tmp_v6/empty-curl"
video_ok() { return 1; }
_empty_out="$(resolve_video /black-clover-season-2-episode-3-subtitle-indonesia/ best 2>/dev/null)"
_empty_rc=$?
assert_eq "1" "$_empty_rc" "v6 resolve_video fails when mirrors are empty"
assert_eq "" "$_empty_out" "v6 resolve_video prints no URL for empty mirrors"

curl_exe="$_fake_curl"
video_ok() { return 1; }
_fail_out="$(resolve_video /black-clover-season-2-episode-3-subtitle-indonesia/ best 2>/dev/null)"
_fail_rc=$?
assert_eq "1" "$_fail_rc" "v6 resolve_video fails when every mirror URL fails"
assert_eq "" "$_fail_out" "v6 resolve_video prints no URL when every mirror URL fails"
curl_exe="$_saved_curl"
rm -rf "$_tmp_v6"

# v6 self-update and help.
assert_eq "0" "$(version_gt 6.0.0 5.9.9; echo $?)" \
    "v6 version_gt accepts a newer version"
assert_eq "1" "$(version_gt 6.0.0 6.0.0; echo $?)" \
    "v6 version_gt rejects an equal version"

_tmp_v6_update="$(mktemp -d 2>/dev/null || mktemp -d -t ani-id-v6-update)"
_copy_v6="$_tmp_v6_update/ani-id-cli-v6"
_remote_v6="$_tmp_v6_update/remote.sh"

cp ../ani-id-cli-v6 "$_copy_v6"
chmod 755 "$_copy_v6"
printf '#!/bin/sh\n# ani-id-cli-v6 - test release\nversion_number="9.9.9"\n# sokuja\n:\n' >"$_remote_v6"

update_url="file://$_remote_v6"
_out_v6="$(self_update "$_copy_v6" 2>&1)"
assert_contains "Updated ani-id-cli-v6: $version_number -> 9.9.9" "$_out_v6" \
    "v6 self_update installs a newer release"
assert_eq "9.9.9" "$(sed -n 's/^version_number="\([^"]*\)".*/\1/p' "$_copy_v6")" \
    "v6 self_update replaces the script"

printf '#!/bin/sh\n# ani-id-cli-v4 - not v6\nversion_number="9.9.9"\n# mirainime\n:\n' >"$_remote_v6"
assert_eq "1" "$( (self_update "$_copy_v6") >/dev/null 2>&1; echo $?)" \
    "v6 self_update rejects the wrong script"

_out_help="$(help_info 2>&1)"
assert_eq "0" "$?" "v6 help exits successfully"
assert_contains "ANI_ID_BASE" "$_out_help" "v6 help lists ANI_ID_BASE"
assert_contains "ani-id-cli-v6" "$_out_help" "v6 help mentions ani-id-cli-v6"

rm -rf "$_tmp_v6_update"

# Restore the real helpers and defaults after the stubs above.
ANI_ID_CLI_LIB=1 . ../ani-id-cli-v6
