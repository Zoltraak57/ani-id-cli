<p align=center>
<br>
<a href="https://github.com/Zoltraak57/ani-id-cli/pulls"><img src="https://img.shields.io/badge/PRs-welcome-brightgreen.svg"></a>
<a href="#tier-1-linux-macos-android"><img src="https://img.shields.io/badge/os-linux-brightgreen"></a>
<a href="#tier-1-linux-macos-android"><img src="https://img.shields.io/badge/os-mac-brightgreen"></a>
<a href="#tier-1-linux-macos-android"><img src="https://img.shields.io/badge/os-android-yellow"></a>
<a href="https://github.com/Zoltraak57"><img src="https://img.shields.io/badge/Maintainer-Zoltraak57-blue.svg" alt="Maintainer"></a>
<a href="https://github.com/Zoltraak57/ani-id-cli"><img src="https://img.shields.io/badge/Code-POSIX%20sh-blue.svg" alt="Code"></a>
<a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License MIT"></a>
<br>
</p>

<p align=center>
<img width="760" height="256" alt="logo-bubble" src="https://github.com/user-attachments/assets/1ff74a54-50c5-4d88-85a7-4ea428f4f3b4" />
</p>

<p align=center>
<b>English</b> · <a href="README.id.md">🇮🇩Bahasa Indonesia</a>
</p>

<p align=center>
Inspired by <a href="https://github.com/pystardust/ani-cli">ani-cli</a>
</p>

<h3 align="center">
A shell CLI to search, stream, and download Indonesian-subtitled anime.
<code>ani-id-cli</code> runs the recommended source,
<a href="https://x7.sokuja.uk/">sokuja.uk</a>.
</h3>

<h1 align="center">
Showcase
</h1>

[ani-cli-demo.webm](https://github.com/user-attachments/assets/d28ca585-79f2-422d-bfeb-62c1dbff4a96)

## Table of Contents

- [Something broke](#something-broke)
- [Install](#install)
  - [Tier 1: Linux, macOS, Android](#tier-1-linux-macos-android)
  - [From source](#from-source)
- [Uninstall](#uninstall)
- [Update](#update)
- [Dependencies](#dependencies)
- [Usage](#usage)
- [Default source](#default-source)
- [v1: otakudesu.show](#v1-otakudesushow)
- [v2: nimegami.id](#v2-nimegamiid)
- [v3: anime-indo.lol](#v3-anime-indolol)
- [v4: mirainime.com](#v4-mirainimecom)
- [v5: sokuja.uk](#v5-sokujauk)
- [FAQ](#faq)
- [Contributing](#contributing)
- [License](#license)
- [Disclaimer](#disclaimer)

## Something broke

If a video fails to play, run the command again. The CLI already tries other
mirrors automatically and picks a URL that actually responds.

To see the URL it picked:

```sh
ani-id-cli --debug -e 1 "anime title"
```

If it still fails, make sure you are on the latest version:

```sh
git pull
```

If the default version still cannot play anything, the source site may be down
or blocked. Every version scrapes a different site, so try another one:

```sh
ani-id-cli-v1 "anime title"   # otakudesu.show
ani-id-cli-v2 "anime title"   # nimegami.id
ani-id-cli-v3 "anime title"   # anime-indo.lol
ani-id-cli-v4 "anime title"   # mirainime.com
```

Catalogues differ between sources. If the anime you are looking for is missing,
or its episode list is incomplete, check the other versions — the title may be
available there.

Then open an [issue](https://github.com/Zoltraak57/ani-id-cli/issues) with the
`--debug` output and the name of the failing episode.

## Install

### Quick install

Linux, macOS, and Termux. This installs the launcher and the recommended
source, **v5 (sokuja.uk)**:

```sh
curl -fsSL https://raw.githubusercontent.com/Zoltraak57/ani-id-cli/main/install.sh | sh
```

To choose another source, run the installer locally and pick from the menu:

```sh
sh install.sh
```

```text
  1) v5 - sokuja.uk       (Recommended)
  2) v1 - otakudesu.show
  3) v2 - nimegami.id
  4) v3 - anime-indo.lol
  5) v4 - mirainime.com
  6) all sources (v1-v5)
```

Or pass the choice directly:

```sh
curl -fsSL https://raw.githubusercontent.com/Zoltraak57/ani-id-cli/main/install.sh | sh -s -- --version v3
```

The installer writes the chosen default to
`~/.config/ani-id-cli/default`; the launcher reads it. `ANI_ID_DEFAULT`
still overrides it.

| Flag | Default | Description |
| --- | --- | --- |
| `--version v1\|v2\|v3\|v4\|v5\|all` | `v5` | Source to install (v5 is recommended) |
| `--prefix DIR` | `~/.local/bin` | Install directory |
| `--lang en\|id` | locale | Installer language |
| `--yes` | off | Skip the menu and confirmation |
| `--no-deps` | off | Skip dependency checks |
| `--list` | | List the sources |
| `-h, --help` | | Help |

For the Indonesian installer use `install.id.sh`:

```sh
curl -fsSL https://raw.githubusercontent.com/Zoltraak57/ani-id-cli/main/install.id.sh | sh
```

### Tier 1: Linux, macOS, Android

*Supported and tested platforms.*

<details><summary><b>Linux</b></summary>

#### Debian / Ubuntu

Download the `.deb` from the [latest release](https://github.com/Zoltraak57/ani-id-cli/releases/latest):

```sh
wget https://github.com/Zoltraak57/ani-id-cli/releases/latest/download/ani-id-cli_0.2.0_all.deb
sudo apt install ./ani-id-cli_0.2.0_all.deb
```

#### Arch / CachyOS

Build from the AUR recipe bundled in the repo:

```sh
git clone https://github.com/Zoltraak57/ani-id-cli.git
cd ani-id-cli/packaging/aur
makepkg -si
```


#### Other distros

Use the [install from source](#from-source). Make sure `curl`, `fzf`, and
`mpv`/`vlc` are available.

</details>

<details><summary><b>macOS</b></summary>

Install the dependencies with Homebrew:

```sh
brew install fzf mpv yt-dlp
```

Then install the CLI from source:

```sh
git clone https://github.com/Zoltraak57/ani-id-cli.git
cd ani-id-cli
mkdir -p ~/.local/bin
cp ani-id-cli ani-id-cli-v5 ~/.local/bin/
chmod +x ~/.local/bin/ani-id-cli ~/.local/bin/ani-id-cli-v5
```

`ani-id-cli` is the launcher and `ani-id-cli-v5` is the recommended source it
runs. Install `ani-id-cli-v1`, `ani-id-cli-v2`, `ani-id-cli-v3`, or
`ani-id-cli-v4` too if you want the other catalogues.

Make sure `~/.local/bin` is on your `PATH`.

</details>

<details><summary><b>Android (Termux)</b></summary>

Install Termux, then:

```sh
pkg up -y
pkg install curl fzf python termux-am git
pip install yt-dlp
```

Install the CLI:

```sh
git clone https://github.com/Zoltraak57/ani-id-cli.git
cd ani-id-cli
install -Dm755 ani-id-cli "$PREFIX/bin/ani-id-cli"
install -Dm755 ani-id-cli-v5 "$PREFIX/bin/ani-id-cli-v5"
```

On Android 14, `termux-am` is required so the `am` command can launch other
apps.

#### Player

Use the **mpv** or **VLC** APK from the Play Store/F-Droid, not the `mpv`
package from the Termux repo. Termux cannot see APKs, so the automatic player
check is skipped and the CLI only prints a warning.

For mpv:

- Run `termux-setup-storage` and allow storage access.
- Open **MPV → Settings → Advanced → mpv.conf**, then add:

  ```txt
  include="/storage/emulated/0/mpv/mpv.config.mp4"
  ```

- Allow storage access (photos/videos on newer Android) for both Termux and mpv.

The CLI writes the referrer and User-Agent into that file before playing,
because mpv-android does not accept playback options through an intent.

VLC needs no extra config; select it with:

```sh
ani-id-cli --vlc "anime title"
```

#### Note

If you still want to use the `mpv` package from Termux (not the APK), playback
only shows up in the terminal:

```sh
ANI_ID_PLAYER_FLAGS="--vo=tct" ani-id-cli --no-detach "one piece"
```

</details>

### From source

Good for other distros or if you want the latest version. Install the
[dependencies](#dependencies) first.

```sh
git clone https://github.com/Zoltraak57/ani-id-cli.git
cd ani-id-cli
mkdir -p ~/.local/bin
cp ani-id-cli ani-id-cli-v5 ~/.local/bin/
chmod +x ~/.local/bin/ani-id-cli ~/.local/bin/ani-id-cli-v5
```

`ani-id-cli` is the launcher and `ani-id-cli-v5` is the recommended source it
runs. Install `ani-id-cli-v1`, `ani-id-cli-v2`, `ani-id-cli-v3`, or
`ani-id-cli-v4` too if you want the other catalogues.

Make sure `~/.local/bin` is on your `PATH`.

## Uninstall

<details>

- Debian/Ubuntu:

  ```sh
  sudo apt remove ani-id-cli
  ```

- Arch/CachyOS:

- Manual:

  ```sh
  rm -f ~/.local/bin/ani-id-cli ~/.local/bin/ani-id-cli-v1 \
        ~/.local/bin/ani-id-cli-v2 ~/.local/bin/ani-id-cli-v3 \
        ~/.local/bin/ani-id-cli-v4 ~/.local/bin/ani-id-cli-v5
  ```

- Termux:

  ```sh
  rm -f "$PREFIX/bin/ani-id-cli" "$PREFIX/bin/ani-id-cli-v1" \
        "$PREFIX/bin/ani-id-cli-v2" "$PREFIX/bin/ani-id-cli-v3" \
        "$PREFIX/bin/ani-id-cli-v4" "$PREFIX/bin/ani-id-cli-v5"
  ```

Remove the watch history:

```sh
rm -rf ~/.local/state/ani-id-cli
rm -rf ~/.local/state/ani-id-cli-v2 ~/.local/state/ani-id-cli-v3 ~/.local/state/ani-id-cli-v4 ~/.local/state/ani-id-cli-v5
```

</details>

## Update

```sh
ani-id-cli -U
```

`-U` downloads the newest script from the `main` branch, compares its
`version_number` with the running copy, and replaces the file only when the
remote version is newer. The download is checked for a valid shebang, the
`ani-id-cli` header, and `sh -n` syntax before it is installed.

`ani-id-cli -U` updates the source currently selected by the launcher. Every
version can also update itself from its own file:

```sh
ani-id-cli-v1 -U
ani-id-cli-v2 -U
ani-id-cli-v3 -U
ani-id-cli-v4 -U
ani-id-cli-v5 -U
```

Older installs whose default is still v1 remain on v1 after `-U`. To move to
the new default v5, run the installer once again; it replaces the launcher and
writes `v5` to `~/.config/ani-id-cli/default`. Existing history is kept.

Set `ANI_ID_UPDATE_URL` to point at another copy (used by the tests).

## Dependencies

- `curl`
- `sed`, `grep`, `awk`
- `fzf` (or `rofi`/`dmenu`)
- `mpv` or `vlc`
- `yt-dlp` for downloads (falls back to `curl`)
- `ffmpeg` for HLS downloads when `yt-dlp` is missing
- `termux-am` and `python` on Android

## Usage

```sh
ani-id-cli one piece
ani-id-cli -q 720p -e 5-7 "ao ashi season 2"
ani-id-cli -d -e 1 "kimi no na wa"
ani-id-cli -c
ani-id-cli --debug -e 1 "ao ashi season 2"
```

Quotes around the title are stripped automatically, so `"Horimiya"` and
`Horimiya` both work. Queries are also trimmed of extra whitespace.

### Options

| Option | Description |
| --- | --- |
| `-q, --quality <best\|720p\|480p\|360p>` | Video quality (default `best`) |
| `-e, -r, --episode, --range <spec>` | Episode number, range (`5-7`), or list (`"5 6"`) |
| `-d, --download` | Download instead of play |
| `-c, --continue` | Continue from history |
| `-S, --select-nth <n>` | Pick the n-th search/history result without the menu |
| `--debug` | Print the video URL and exit |
| `--vlc` | Use `vlc` instead of `mpv` |
| `--no-detach` | Keep the player in the foreground |
| `-U, --update` | Update to the newest version |
| `-h, --help` | Help |
| `-V, --version` | Version |

After an episode plays, the menu offers `next`, `replay`, `previous`,
`select`, `change_quality`, and `quit`.

### Environment

| Variable | Default | Description |
| --- | --- | --- |
| `ANI_ID_BASE` | source's own domain | Override the source domain (`https://x7.sokuja.uk/` for the default v5) |
| `ANI_ID_DEFAULT` | `v5` | Source used by the `ani-id-cli` launcher (`v1`–`v5`) |
| `ANI_ID_CONFIG` | `~/.config/ani-id-cli/default` | File the installer writes and the launcher reads |
| `ANI_ID_PLAYER` | `mpv` then `vlc` | Player |
| `ANI_ID_PLAYER_FLAGS` | empty | Extra player arguments |
| `ANI_ID_QUALITY` | `best` | Default quality |
| `ANI_ID_DOWNLOAD_DIR` | `.` | Download folder |
| `ANI_ID_HIST_DIR` | per version | History folder (e.g. `~/.local/state/ani-id-cli-v1`) |
| `ANI_ID_MENU` | `fzf` | Menu program |
| `ANI_ID_CURL` | `curl` | curl binary |
| `ANI_ID_UPDATE_URL` | GitHub raw `main` | Script URL used by `-U` |

## Default source

`ani-id-cli` is a small launcher. It runs the recommended source, currently
**v5 (sokuja.uk)**, and forwards every flag to it. All versions can be
installed side by side and keep separate history.

```sh
ani-id-cli one piece                     # v5, the default
ani-id-cli-v3 one piece                  # anime-indo.lol
ANI_ID_DEFAULT=v3 ani-id-cli one piece   # same, through the launcher
```

v5 is the default because sokuja.uk offers direct mp4 mirrors, reliable
quality fallback, and a complete episode list. If the default site is down or
a title is missing, try `ani-id-cli-v1`, `ani-id-cli-v2`, `ani-id-cli-v3`,
or `ani-id-cli-v4`; each one scrapes a different site. Older installs can
switch their default to v5 by running the installer once.

## v1: otakudesu.show

`ani-id-cli-v1` is the original source, scraping
[otakudesu.show](https://otakudesu.show). It is kept for compatibility with
older links and history.

```sh
ani-id-cli-v1 one piece
ani-id-cli-v1 -d -e 1 "kimi no na wa"
ani-id-cli-v1 -c
ani-id-cli-v1 --debug -e 1 naruto
```

Install it next to the default launcher:

```sh
cp ani-id-cli-v1 ~/.local/bin/ani-id-cli-v1
chmod +x ~/.local/bin/ani-id-cli-v1
```

History keeps the original `~/.local/state/ani-id-cli/history` path, so watch
progress from older installs is not lost.

## v2: nimegami.id

`ani-id-cli-v2` is the second source, scraping
[nimegami.id](https://nimegami.id). Same flow and the same flags, but a
monochrome UI: white and bold only, no colours. Both scripts live in this
repo and can be installed side by side.

```sh
ani-id-cli-v2 one piece
ani-id-cli-v2 -q 720p -e 5-7 "ao ashi season 2"
ani-id-cli-v2 -d -e 1 "kimi no na wa"
ani-id-cli-v2 -c
ani-id-cli-v2 --debug -e 1 "boruto"
```

Install it next to the default launcher:

```sh
cp ani-id-cli-v2 ~/.local/bin/ani-id-cli-v2
chmod +x ~/.local/bin/ani-id-cli-v2
```

Qualities are `best`, `1080p`, `720p`, `480p`, `360p`, and `Original`
(nimegami's own label). `best` picks the highest available; nimegami's own
player is preferred over external mirrors.

`ani-id-cli-v2` reads the episode list from nimegami's Next.js payload and the
stream URL from the player page, so no browser or JavaScript is needed. History
is kept separately in `~/.local/state/ani-id-cli-v2/history`.

## v3: anime-indo.lol

`ani-id-cli-v3` is the third source, scraping
[anime-indo.lol](https://anime-indo.lol). Same flow and the same flags. The
site is plain HTML, so both search and episode lists work without a browser.

```sh
ani-id-cli-v3 one piece
ani-id-cli-v3 -q 720p -e 5-7 "one piece"
ani-id-cli-v3 -d -e 1 naruto
ani-id-cli-v3 -c
ani-id-cli-v3 --debug -e 1 naruto
```

Install it next to the default launcher and the other versions:

```sh
cp ani-id-cli-v3 ~/.local/bin/ani-id-cli-v3
chmod +x ~/.local/bin/ani-id-cli-v3
```

Qualities are `best`, `1080p`, `720p`, `480p`, and `360p`. The site serves
HLS playlists with 480p/720p/1080p variants; `best` leaves the master playlist
to the player, and a fixed quality picks that variant when it exists. The
`cepat` mirror is tried first, then the Google-hosted mp4, then gdplayer.

`-e` accepts the numbers shown on the anime page, including specials such as
`1004.5`. History is kept separately in
`~/.local/state/ani-id-cli-v3/history`.

For downloads, `yt-dlp` is preferred. Without it, `ffmpeg` copies the HLS
stream; a missing `ffmpeg` is reported with an install hint.

## v4: mirainime.com

`ani-id-cli-v4` is the fourth source, scraping
[mirainime.com](https://mirainime.com). Same flow and the same flags. Search
uses the site's live-search JSON endpoint, and episode lists are paged from the
same JSON API the web player uses.

```sh
ani-id-cli-v4 one piece
ani-id-cli-v4 -q 720p -e 5-7 "black clover season 2"
ani-id-cli-v4 -d -e 1 "chainsaw man movie"
ani-id-cli-v4 -c
ani-id-cli-v4 --debug -e 1 naruto
```

Install it next to the default launcher and the other versions:

```sh
cp ani-id-cli-v4 ~/.local/bin/ani-id-cli-v4
chmod +x ~/.local/bin/ani-id-cli-v4
```

Qualities are `best`, `1080p`, `720p`, `480p`, and `360p`. mirainime exposes a
single HLS "auto" stream plus per-resolution mp4 mirrors (720p/480p/360p, and
1080p for some titles). `best` prefers HLS and falls back to the highest mp4; a
fixed quality picks that mp4 mirror, then the nearest lower one. The stream
endpoint is protected by a cookie-bound token, so the CLI loads the embed page
first and reuses its session. A `Referer` header is required; the CLI passes it
to `mpv`, `vlc`, `yt-dlp`, `ffmpeg`, and `curl`.

Long series are paged 52 episodes at a time, so the first request for titles
such as One Piece takes a few seconds while every page is fetched. History is
kept separately in `~/.local/state/ani-id-cli-v4/history`.

For downloads, `yt-dlp` is preferred. Without it, `ffmpeg` copies the HLS
stream; a direct mp4 falls back to `curl`.

## v5: sokuja.uk

`ani-id-cli-v5` is the default source, scraping
[sokuja.uk](https://x7.sokuja.uk). Same flow and the same flags.

```sh
ani-id-cli-v5 one piece
ani-id-cli-v5 -q 720p -e 5-7 "black clover season 2"
ani-id-cli-v5 -d -e 1 "chainsaw man"
ani-id-cli-v5 -c
ani-id-cli-v5 --debug -e 1 naruto
```

The installer selects it by default. Install it alone with `--version v5` (or
`--version 5`), or with all sources using `--version all`. The base URL can
be overridden with `ANI_ID_BASE` (default `https://x7.sokuja.uk`).

Qualities are `best`, `1080p`, `720p`, `480p`, and `360p`. Search uses the
site's JSON search API, and the anime page carries the full episode list.
Episode playback resolves direct mp4 mirrors from the mirrors JSON API.
`best` picks the highest available height; a fixed quality tries the exact
height, then the nearest lower, then the highest, and warns when it falls back.
If a mirror host fails, the CLI retries the same URL on the other hosts listed
in the same `videoHostFallbackGroups` entry. History is kept separately in
`~/.local/state/ani-id-cli-v5/history`. Downloads prefer `yt-dlp` and otherwise
fall back to `curl`.

## FAQ

<details>

- **Can I change the subtitle language?** The source only provides Indonesian
  subtitles. Toggle subtitles in the player (mpv: press `v`).
- **Is there a dub?** No, this source is Indonesian-subtitled only.
- **Can I use VLC?** Yes: `--vlc` or `ANI_ID_PLAYER=vlc`.
- **Can I set the resolution?** Yes: `-q 720p`, `-q 480p`, `-q 360p`, or `-q best`.
- **How do I download?** Use `-d`; files land in the working directory.
- **Change the download folder?** Set `ANI_ID_DOWNLOAD_DIR`.
- **Download many episodes?** `-d -e 1-12`.
- **Resume from the last episode?** `-c`.
- **Where is the history stored?** `~/.local/state/ani-id-cli/history`.
- **Why does playback fail on Termux?** Use the mpv/VLC APK, see the
  [Android (Termux)](#tier-1-linux-macos-android) section.

**Note:** every feature is listed in `ani-id-cli --help`.

</details>

## Contributing

Pull requests are welcome. For bugs or feature requests, open an
[issue](https://github.com/Zoltraak57/ani-id-cli/issues).

Before sending a PR, run the tests:

```sh
sh tests/run.sh
```

The tests never touch the network; every parser is tested against HTML
fixtures in `tests/fixtures`.

## License

MIT. See [LICENSE](LICENSE).

## Disclaimer

This project is only a client tool. No video is hosted here. All content comes
from otakudesu.show, nimegami.id, anime-indo.lol, mirainime.com, sokuja.uk,
and third parties; use it responsibly and follow the laws that apply in your
region.
