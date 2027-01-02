# ani-id-cli-v5 (sokuja.uk) — Design

## Why

`x7.sokuja.uk` exposes direct MP4 mirrors per quality through public JSON APIs,
with no ad/premium gate. Users want a fifth source for the family, and it
becomes the recommended default because downloads are direct and reliable.
The sokuja source takes the v5 name and version.

## Goals

- New standalone POSIX sh script `ani-id-cli-v5` with the same CLI contract as
  v1–v4: search, episode pick, `-q`, `-e`, `-c`, `-S`, `-d`, `--debug`,
  `--vlc`, `--no-detach`, `-U`, `-h`, `-V`, history, Termux/Android players.
- Resolve direct MP4 URLs from sokuja, with quality selection and host fallback.
- Make v5 the default source in the launcher, both installers, and docs.
- Keep v1–v4 installed and self-updating through their own `-U`; existing
  installs switch to the v5 default by re-running the installer once.
- Offline fixture tests for all new behavior.

## Non-goals

- Automatic migration of existing configs during `-U` (chosen migration:
  re-run installer).
- Replacing or removing v1–v4 scripts, histories, or update URLs.
- Login/account, comments, bookmarks, batch download, or subtitle track menus.
- New runtime dependencies (no Python/Node/jq); stays `sh` + `curl`/`sed`/`awk`.

## Approaches

- **A (chosen):** POSIX sh following v1–v4, using sokuja's JSON APIs and HTML
  RSC payload, reusing v4's player/history/download/update structure.
- **B (rejected):** Python JSON helper — more robust parsing, but adds a
  dependency and breaks the repo's script style.
- **C (rejected):** headless browser/yt-dlp wrapper — heavy and fragile; direct
  MP4 links are already exposed by the API.
- **Migration A (rejected):** replace `ani-id-cli-v1` with v5 code so `-U`
  migrates automatically; rejected because it conflates source versions and
  breaks old-source expectations.
- **Migration B (rejected):** keep v1 as default; rejected because v5 is the
  intended recommended source.
- **Migration C (chosen):** new installs default to v5; existing v1–v4 keep
  updating with `-U`; re-running the installer writes `v5` to the default
  config without touching history.

## Site API (verified 2027-01-01)

- Base: `https://x7.sokuja.uk` (`ANI_ID_BASE`).
- Search: `GET /api/search/?q=<query>&limit=20` → `{"results":[{"slug","title",...}]}`.
- Anime page: `/anime/<slug>/` server-rendered RSC HTML contains the full
  episode list (escaped JSON objects with `slug`, `title`, `episodeNumber`).
- Episode page: `/<episode-slug>/` contains escaped JSON with `episodeId`.
- Mirrors: `GET /api/video-mirrors/?e=<episodeId>` →
  `{"mirrors":[{"embedUrl","embedType","quality","serverName"}],
    "videoHostFallbacks":[...],"videoHostFallbackGroups":[[...]]}`.
  Entries with `embedType` `mp4` or `raw` are playable directly.
- Captured live samples exist for all of these (search JSON, anime RSC HTML,
  episode HTML, mirrors JSON); test fixtures are trimmed from those real
  responses, not invented from the field names.

### Host fallback semantics

- `videoHostFallbackGroups` is an array of hostname arrays, e.g.
  `[["storages.sokuja.uk","ww.opqrstuvwxyz.uk","youtube.jantan.net","storages.sokuja.id"],
    ["global.nontony.uk","global.gyebcnc.uk"]]`.
- For a mirror URL, find the group containing its host and build candidates by
  replacing only the URL hostname with each other host in that group (same
  scheme/path/query), original URL first, deduplicated. Unknown hosts produce
  only the original URL.
- `videoHostFallbacks` is the flat host list the web player uses for preconnect
  hints; v5 does not use it to build URLs.

## Design

### Script `ani-id-cli-v5`

- Version `5.0.0`; header comment names sokuja.uk; `ANI_ID_UPDATE_URL`
  defaults to raw GitHub `main/ani-id-cli-v5`; self-update validates shebang,
  `sokuja` marker, `sh -n`, and newer version.
- Search flow: `search()` calls `/api/search/?q=...&limit=20`; `parse_search`
  prints `/anime/<slug>\t<title>` (unescaped). Menu/history behave like v4.
- Episode list: fetch anime page (`$base_url$anime_path/`); `parse_episodes`
  unescapes RSC quotes and extracts `episodeNumber` + `slug` pairs, keeps
  numeric `episodeNumber > 0`, emits `<num>\t/<slug>/`, deduplicated and sorted
  numerically. Long series return all episodes from the page payload.
- Resolve: fetch episode page, parse first `episodeId`, request
  `/api/video-mirrors/?e=<id>`, parse playable mirrors
  (`quality` height + `embedUrl`) and fallback groups.
- Quality/fallback:
  - `best` prefers highest available height (1080 > 720 > 480 > ...).
  - Fixed `-q` prefers exact height, then nearest lower, then highest.
  - For each mirror URL, candidates are the original URL followed by the same
    URL with its host swapped to other hosts in its same
    `videoHostFallbackGroups` entry; validate with `video_ok` (200/206 Range)
    before printing/playing.
  - If the preferred quality has no playable URL, fall back to the next
    candidate height and warn (same spirit as v4).
- Playback/download: direct MP4 passed to mpv/vlc/Android intents with UA and
  Referer; `-d` uses `yt-dlp` if present, otherwise `curl` direct download to
  `$ANI_ID_DOWNLOAD_DIR`; `--debug` prints `Video: <url>`.
- History: `~/.local/state/ani-id-cli-v5/history` (`ANI_ID_HIST_DIR` override).
- Env vars mirror v4: `ANI_ID_BASE`, `ANI_ID_CURL`, `ANI_ID_QUALITY`,
  `ANI_ID_MENU`, `ANI_ID_PLAYER`, `ANI_ID_PLAYER_FLAGS`, `ANI_ID_HIST_DIR`,
  `ANI_ID_DOWNLOAD_DIR`, `ANI_ID_UPDATE_URL`.
- `ANI_ID_CLI_LIB=1` sources functions only for tests.

### Launcher and installers

- `ani-id-cli`: accepts `1`–`5` and `v1`–`v5` in config and `ANI_ID_DEFAULT`;
  defaults to `v5` when no config or env is present; error text lists v5.
- `install.sh` and `install.id.sh`: default source is `v5`; `--version`
  accepts `v1|v2|v3|v4|v5|all` plus numeric `1`–`5` and `all`; `--list` shows
  `v5  sokuja.uk` marked recommended first; interactive menu is
  `1) v5`, `2) v1`, `3) v2`, `4) v3`, `5) v4`, `6) all` with default 1;
  `all` installs `ani-id-cli` + v1–v5 and writes `v5` to the default config.
- Migration: re-running the installer writes `v5` to the config and replaces
  the launcher, keeping `~/.local/state/**` history. `-U` in old v1–v4 scripts
  still fetches their own `ani-id-cli-vN` files.
- Menu/interactive tests updated for the new ordering.

### Tests and fixtures

New fixtures under `tests/fixtures/`: `sokuja_search.json`,
`sokuja_anime.html` (trimmed real RSC payload with episodes),
`sokuja_episode.html` (trimmed page with `episodeId`),
`sokuja_mirrors.json` (mirrors + fallback groups). New `tests/test_v5.sh`
covers parser functions, quality selection, fallback host candidates,
`resolve_video` via fake `ANI_ID_CURL` fixture (no network), and self-update.
Update `tests/test_default.sh` and `tests/test_install.sh` for the v5 default,
installer migration, and old-source `-U` URLs, keeping the whole
`sh tests/run.sh` suite green and network-free.

### Docs

Add v5 section, env/install/source list updates to `README.md` and
`README.id.md`; document v5 as the default and explain that older installs
switch by re-running the installer once while keeping history.
