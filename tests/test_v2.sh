# ani-id-cli-v2 tests: nimegami.id parsers.
# Sourced last by tests/run.sh, so replacing the v1 functions is safe here.
ANI_ID_CLI_LIB=1 . ../ani-id-cli-v2

_fixtures="fixtures"

_parsed_search="$(cat "$_fixtures/nimegami_search.html" | parse_search)"
assert_eq "$(printf '/shingeki-no-kyojin-sub-indo/\tShingeki no Kyojin\n/kimi-no-na-wa-sub-indo/\tKimi no Na wa & Movie')" \
    "$_parsed_search" "parse_search returns url and decoded title"

_parsed_eps="$(cat "$_fixtures/nimegami_anime.html" | parse_episodes)"
assert_eq "4" "$(printf '%s\n' "$_parsed_eps" | wc -l | tr -d '[:space:]')" "parse_episodes keeps episode entries only"
assert_eq "$(printf '1\t360p\t/snk/streaming/1/360p/tok1/\n1\t360p\thttps://letsupload.co/a/ep1-360p.mp4\n1\t720p\t/snk/streaming/1/720p/tok2/\n2\t720p\t/snk/streaming/2/720p/tok3/')" \
    "$_parsed_eps" "parse_episodes maps episode, quality and playUrl"

_episode_maps="$_parsed_eps"
assert_eq "/snk/streaming/1/720p/tok2/" "$(episode_urls 1 best | head -n 1)" "episode_urls prefers the highest quality"
assert_eq "/snk/streaming/1/360p/tok1/" "$(episode_urls 1 360p | head -n 1)" "episode_urls prefers nimegami over a mirror at the same quality"
assert_eq "https://letsupload.co/a/ep1-360p.mp4" "$(episode_urls 1 360p | tail -n 1)" "episode_urls keeps mirrors as fallbacks"
assert_eq "" "$(episode_urls 9 best)" "episode_urls returns nothing for an unknown episode"

assert_eq "https://stream-stor.berkasdrive.com/v/v1.abc123?expire=1&id=9" \
    "$(cat "$_fixtures/nimegami_stream.html" | parse_video_url)" \
    "parse_video_url reads data-src and decodes entities"
assert_eq "https://workers-anime.berkasdrive.com/https://rr4---sn.googlevideo.com/videoplayback?expire=1&itag=18&mime=video%2Fmp4" \
    "$(cat "$_fixtures/nimegami_worker.html" | parse_video_url)" \
    "parse_video_url reads the worker video tag"
assert_eq "" "$(printf '<main data-src="/assets/player/x.webp"></main>' | parse_video_url)" \
    "parse_video_url ignores relative placeholders"

assert_eq "Select episode: " "$( ( menu_program=dmenu; menu_label "Select" "episode: " ) )" \
    "menu_label stays plain for dmenu"
assert_eq "$(printf '\033[1mSelect\033[0m episode: ')" \
    "$( ( menu_program=fzf; menu_label "Select" "episode: " ) )" \
    "menu_label only bolds the label, no colours"

_eps_list="$(printf '1\n2\n3' )"
assert_eq "2" "$(next_after 1 "$_eps_list")" "v2 next_after moves forward"
assert_eq "3" "$(next_after 3 "$_eps_list")" "v2 next_after stays on the last episode"
assert_eq "1" "$(next_after 99 "$_eps_list")" "v2 next_after falls back to the first episode"
assert_eq "2" "$(expand_range 2 "$(printf '1\n2\n3')")" "v2 expand_range accepts a single episode"
assert_eq "$(printf '2\n3')" "$(expand_range 2-3 "$(printf '1\n2\n3')")" "v2 expand_range accepts a range"
