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
<a href="README.md">English</a> · <b>Bahasa Indonesia</b>
</p>

<p align=center>
Inspired by <a href="https://github.com/pystardust/ani-cli">ani-cli</a>
</p>

<h3 align="center">
CLI shell untuk mencari, streaming, dan mengunduh anime subtitle Indonesia.
<code>ani-id-cli</code> menjalankan sumber rekomendasi,
<a href="https://x7.sokuja.uk/">sokuja.uk</a>.
</h3>

<h1 align="center">
Showcase
</h1>

[ani-cli-demo.webm](https://github.com/user-attachments/assets/d28ca585-79f2-422d-bfeb-62c1dbff4a96)

## Table of Contents

- [Kalau ada error](#kalau-ada-error)
- [Install](#install)
  - [Tier 1: Linux, macOS, Android](#tier-1-linux-macos-android)
  - [Dari source](#dari-source)
- [Uninstall](#uninstall)
- [Update](#update)
- [Dependensi](#dependensi)
- [Penggunaan](#penggunaan)
- [Sumber default](#sumber-default)
- [v1: otakudesu.show](#v1-otakudesushow)
- [v2: nimegami.id](#v2-nimegamiid)
- [v3: anime-indo.lol](#v3-anime-indolol)
- [v4: mirainime.com](#v4-mirainimecom)
- [v5: sokuja.uk](#v5-sokujauk)
- [FAQ](#faq)
- [Kontribusi](#kontribusi)
- [Lisensi](#lisensi)
- [Disclaimer](#disclaimer)

## Kalau ada error

Kalau video gagal diputar, coba ulangi perintahnya. CLI sudah mencoba mirror
lain secara otomatis dan memilih URL yang benar-benar merespons.

Untuk melihat URL yang dipilih:

```sh
ani-id-cli --debug -e 1 "judul anime"
```

Kalau masih bermasalah, pastikan sudah versi terbaru:

```sh
git pull
```

Kalau versi default tetap tidak bisa memutar apa pun, situs sumbernya mungkin
sedang down atau diblokir. Setiap versi mengambil data dari situs berbeda, jadi
coba versi lainnya:

```sh
ani-id-cli-v1 "judul anime"   # otakudesu.show
ani-id-cli-v2 "judul anime"   # nimegami.id
ani-id-cli-v3 "judul anime"   # anime-indo.lol
ani-id-cli-v4 "judul anime"   # mirainime.com
```

Katalog tiap sumber berbeda. Kalau anime yang dicari tidak ada, atau daftar
episodenya tidak lengkap, cek versi lainnya — judul itu mungkin tersedia di
sana.

Lalu buka [issue](https://github.com/Zoltraak57/ani-id-cli/issues) dengan
output `--debug` dan nama episode yang gagal.

## Install

### Quick install

Linux, macOS, dan Termux. Perintah ini memasang launcher dan sumber
rekomendasi, **v5 (sokuja.uk)**:

```sh
curl -fsSL https://raw.githubusercontent.com/Zoltraak57/ani-id-cli/main/install.id.sh | sh
```

Ingin memilih sumber lain? Jalankan installer secara lokal lalu pilih dari menu:

```sh
sh install.id.sh
```

```text
  1) v5 - sokuja.uk       (Rekomendasi)
  2) v1 - otakudesu.show
  3) v2 - nimegami.id
  4) v3 - anime-indo.lol
  5) v4 - mirainime.com
  6) semua sumber (v1-v5)
```

Atau langsung sebutkan pilihannya:

```sh
curl -fsSL https://raw.githubusercontent.com/Zoltraak57/ani-id-cli/main/install.id.sh | sh -s -- --version v3
```

Installer menulis default pilihan ke `~/.config/ani-id-cli/default` dan
launcher membacanya. `ANI_ID_DEFAULT` tetap menimpa nilainya.

| Opsi | Default | Keterangan |
| --- | --- | --- |
| `--version v1\|v2\|v3\|v4\|v5\|all` | `v5` | Sumber yang dipasang (v5 direkomendasikan) |
| `--prefix DIR` | `~/.local/bin` | Folder instalasi |
| `--lang en\|id` | locale | Bahasa installer |
| `--yes` | mati | Lewati menu dan konfirmasi |
| `--no-deps` | mati | Lewati pemeriksaan dependensi |
| `--list` | | Tampilkan sumber |
| `-h, --help` | | Bantuan |

Untuk installer bahasa Inggris pakai `install.sh`.

### Tier 1: Linux, macOS, Android

*Platform yang didukung dan diuji.*

<details><summary><b>Linux</b></summary>

#### Debian / Ubuntu

Unduh `.deb` dari [release terbaru](https://github.com/Zoltraak57/ani-id-cli/releases/latest):

```sh
wget https://github.com/Zoltraak57/ani-id-cli/releases/latest/download/ani-id-cli_0.2.0_all.deb
sudo apt install ./ani-id-cli_0.2.0_all.deb
```

#### Arch / CachyOS

Build dari resep AUR yang ada di repo:

```sh
git clone https://github.com/Zoltraak57/ani-id-cli.git
cd ani-id-cli/packaging/aur
makepkg -si
```

Setelah paket dipublikasikan ke AUR, bisa juga:

```sh
yay -S ani-id-cli
```

#### Distro lain

Gunakan [instalasi dari source](#dari-source). Pastikan `curl`, `fzf`, dan
`mpv`/`vlc` tersedia.

</details>

<details><summary><b>macOS</b></summary>

Install dependensi dengan Homebrew:

```sh
brew install fzf mpv yt-dlp
```

Lalu install CLI dari source:

```sh
git clone https://github.com/Zoltraak57/ani-id-cli.git
cd ani-id-cli
mkdir -p ~/.local/bin
cp ani-id-cli ani-id-cli-v5 ~/.local/bin/
chmod +x ~/.local/bin/ani-id-cli ~/.local/bin/ani-id-cli-v5
```

`ani-id-cli` adalah launcher dan `ani-id-cli-v5` adalah sumber rekomendasi yang
dijalankannya. Pasang juga `ani-id-cli-v1`, `ani-id-cli-v2`, `ani-id-cli-v3`,
atau `ani-id-cli-v4` kalau ingin katalog lainnya.

Pastikan `~/.local/bin` ada di `PATH`.

</details>

<details><summary><b>Android (Termux)</b></summary>

Install Termux, lalu:

```sh
pkg up -y
pkg install curl fzf python termux-am git
pip install yt-dlp
```

Install CLI:

```sh
git clone https://github.com/Zoltraak57/ani-id-cli.git
cd ani-id-cli
install -Dm755 ani-id-cli "$PREFIX/bin/ani-id-cli"
install -Dm755 ani-id-cli-v5 "$PREFIX/bin/ani-id-cli-v5"
```

Di Android 14, `termux-am` wajib dipasang supaya perintah `am` bisa membuka
aplikasi lain.

#### Player

Pakai APK **mpv** atau **VLC** dari Play Store/F-Droid, bukan paket `mpv` dari
repo Termux. APK tidak terlihat dari Termux, jadi pengecekan player otomatis
dilewati dan CLI hanya memberi peringatan.

Untuk mpv:

- Jalankan `termux-setup-storage` dan izinkan akses penyimpanan.
- Buka **MPV → Settings → Advanced → mpv.conf**, lalu tambahkan:

  ```txt
  include="/storage/emulated/0/mpv/mpv.config.mp4"
  ```

- Izinkan akses storage (photos/videos di Android baru) untuk Termux dan mpv.

CLI menulis referrer dan User-Agent ke file itu sebelum memutar, karena
mpv-android tidak menerima opsi playback lewat intent.

VLC tidak butuh config tambahan; pilih dengan:

```sh
ani-id-cli --vlc "judul anime"
```

#### Catatan

Kalau tetap ingin memakai paket `mpv` dari Termux (bukan APK), playback hanya
tampil di terminal:

```sh
ANI_ID_PLAYER_FLAGS="--vo=tct" ani-id-cli --no-detach "one piece"
```

</details>

### Dari source

Cocok untuk distro lain atau kalau ingin versi terbaru. Install dulu
[dependensinya](#dependensi).

```sh
git clone https://github.com/Zoltraak57/ani-id-cli.git
cd ani-id-cli
mkdir -p ~/.local/bin
cp ani-id-cli ani-id-cli-v5 ~/.local/bin/
chmod +x ~/.local/bin/ani-id-cli ~/.local/bin/ani-id-cli-v5
```

`ani-id-cli` adalah launcher dan `ani-id-cli-v5` adalah sumber rekomendasi yang
dijalankannya. Pasang juga `ani-id-cli-v1`, `ani-id-cli-v2`, `ani-id-cli-v3`,
atau `ani-id-cli-v4` kalau ingin katalog lainnya.

Pastikan `~/.local/bin` ada di `PATH`.

## Uninstall

<details>

- Debian/Ubuntu:

  ```sh
  sudo apt remove ani-id-cli
  ```

- Arch/CachyOS:

  ```sh
  sudo pacman -R ani-id-cli
  ```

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

Hapus riwayat tontonan:

```sh
rm -rf ~/.local/state/ani-id-cli
rm -rf ~/.local/state/ani-id-cli-v2 ~/.local/state/ani-id-cli-v3 ~/.local/state/ani-id-cli-v4 ~/.local/state/ani-id-cli-v5
```

</details>

## Update

```sh
ani-id-cli -U
```

`-U` mengunduh skrip terbaru dari branch `main`, membandingkan
`version_number` dengan salinan yang sedang dipakai, lalu mengganti file hanya
kalau versi remote lebih baru. Hasil unduhan diperiksa shebang, header
`ani-id-cli`, dan sintaks `sh -n` sebelum dipasang.

`ani-id-cli -U` memperbarui sumber yang sedang dipilih launcher. Tiap versi
juga bisa memperbarui dirinya dari filenya sendiri:

```sh
ani-id-cli-v1 -U
ani-id-cli-v2 -U
ani-id-cli-v3 -U
ani-id-cli-v4 -U
ani-id-cli-v5 -U
```

Instalasi lama yang defaultnya masih v1 tetap memakai v1 setelah `-U`. Untuk
pindah ke default baru v5, jalankan installer sekali lagi; installer mengganti
launcher dan menulis `v5` ke `~/.config/ani-id-cli/default`. Riwayat lama tetap
aman.

Set `ANI_ID_UPDATE_URL` untuk menunjuk salinan lain (dipakai oleh tes).

## Dependensi

- `curl`
- `sed`, `grep`, `awk`
- `fzf` (atau `rofi`/`dmenu`)
- `mpv` atau `vlc`
- `yt-dlp` untuk unduh (fallback `curl`)
- `ffmpeg` untuk unduh HLS kalau `yt-dlp` tidak ada
- `termux-am` dan `python` untuk Android

## Penggunaan

```sh
ani-id-cli one piece
ani-id-cli -q 720p -e 5-7 "ao ashi season 2"
ani-id-cli -d -e 1 "kimi no na wa"
ani-id-cli -c
ani-id-cli --debug -e 1 "ao ashi season 2"
```

Tanda kutip di awal/akhir judul otomatis dihapus, jadi `"Horimiya"` dan
`Horimiya` sama-sama bisa. Query juga di-trim dari spasi berlebih.

### Opsi

| Opsi | Keterangan |
| --- | --- |
| `-q, --quality <best\|720p\|480p\|360p>` | Kualitas video (default `best`) |
| `-e, -r, --episode, --range <spec>` | Nomor, rentang (`5-7`), atau daftar (`"5 6"`) episode |
| `-d, --download` | Unduh, jangan putar |
| `-c, --continue` | Lanjut dari riwayat |
| `-S, --select-nth <n>` | Pilih hasil pencarian/riwayat ke-n tanpa menu |
| `--debug` | Cetak URL video lalu keluar |
| `--vlc` | Pakai `vlc`, bukan `mpv` |
| `--no-detach` | Player tetap di foreground |
| `-U, --update` | Perbarui ke versi terbaru |
| `-h, --help` | Bantuan |
| `-V, --version` | Versi |

Setelah memutar episode, tersedia menu `next`, `replay`, `previous`,
`select`, `change_quality`, dan `quit`.

### Environment

| Variabel | Default | Keterangan |
| --- | --- | --- |
| `ANI_ID_BASE` | domain masing-masing | Ganti domain sumber (`https://x7.sokuja.uk/` untuk default v5) |
| `ANI_ID_DEFAULT` | `v5` | Sumber yang dijalankan launcher `ani-id-cli` (`v1`–`v5`) |
| `ANI_ID_CONFIG` | `~/.config/ani-id-cli/default` | File yang ditulis installer dan dibaca launcher |
| `ANI_ID_PLAYER` | `mpv` lalu `vlc` | Player |
| `ANI_ID_PLAYER_FLAGS` | kosong | Argumen tambahan untuk player |
| `ANI_ID_QUALITY` | `best` | Kualitas default |
| `ANI_ID_DOWNLOAD_DIR` | `.` | Folder unduhan |
| `ANI_ID_HIST_DIR` | per versi | Folder riwayat (mis. `~/.local/state/ani-id-cli-v1`) |
| `ANI_ID_MENU` | `fzf` | Program menu |
| `ANI_ID_CURL` | `curl` | Binary curl |
| `ANI_ID_UPDATE_URL` | GitHub raw `main` | URL skrip untuk `-U` |

## Sumber default

`ani-id-cli` adalah launcher kecil. Ia menjalankan sumber rekomendasi, saat ini
**v5 (sokuja.uk)**, dan meneruskan semua opsi ke sana. Semua versi bisa
dipasang berdampingan dan menyimpan riwayat masing-masing.

```sh
ani-id-cli one piece                     # v5, default
ani-id-cli-v3 one piece                  # anime-indo.lol
ANI_ID_DEFAULT=v3 ani-id-cli one piece   # sama, lewat launcher
```

v5 dipilih jadi default karena sokuja.uk menyediakan mirror mp4 langsung,
fallback kualitas yang andal, dan daftar episode lengkap. Kalau situs default
sedang down atau judulnya tidak ada, coba `ani-id-cli-v1`, `ani-id-cli-v2`,
`ani-id-cli-v3`, atau `ani-id-cli-v4`; masing-masing mengambil dari situs
berbeda. Instalasi lama bisa memindahkan default ke v5 dengan menjalankan
installer sekali lagi.

## v1: otakudesu.show

`ani-id-cli-v1` adalah sumber asli, mengambil data dari
[otakudesu.show](https://otakudesu.show). Versi ini dipertahankan untuk
kompatibilitas dengan tautan dan riwayat lama.

```sh
ani-id-cli-v1 one piece
ani-id-cli-v1 -d -e 1 "kimi no na wa"
ani-id-cli-v1 -c
ani-id-cli-v1 --debug -e 1 naruto
```

Pasang di samping launcher default:

```sh
cp ani-id-cli-v1 ~/.local/bin/ani-id-cli-v1
chmod +x ~/.local/bin/ani-id-cli-v1
```

Riwayatnya tetap memakai path lama `~/.local/state/ani-id-cli/history`, jadi
progres tontonan dari instalasi sebelumnya tidak hilang.

## v2: nimegami.id

`ani-id-cli-v2` adalah sumber kedua, mengambil data dari
[nimegami.id](https://nimegami.id). Alur dan opsinya sama, tapi tampilannya
monokrom: hanya putih dan tebal, tanpa warna. Kedua script ada di repo ini dan
bisa dipasang berdampingan.

```sh
ani-id-cli-v2 one piece
ani-id-cli-v2 -q 720p -e 5-7 "ao ashi season 2"
ani-id-cli-v2 -d -e 1 "kimi no na wa"
ani-id-cli-v2 -c
ani-id-cli-v2 --debug -e 1 "boruto"
```

Pasang di samping launcher default:

```sh
cp ani-id-cli-v2 ~/.local/bin/ani-id-cli-v2
chmod +x ~/.local/bin/ani-id-cli-v2
```

Kualitasnya `best`, `1080p`, `720p`, `480p`, `360p`, dan `Original` (label dari
nimegami sendiri). `best` memilih yang tertinggi; player milik nimegami
diutamakan dibanding mirror eksternal.

`ani-id-cli-v2` membaca daftar episode dari payload Next.js nimegami dan URL
stream dari halaman player, jadi tidak butuh browser atau JavaScript. Riwayat
disimpan terpisah di `~/.local/state/ani-id-cli-v2/history`.

## v3: anime-indo.lol

`ani-id-cli-v3` adalah sumber ketiga, mengambil data dari
[anime-indo.lol](https://anime-indo.lol). Alur dan opsinya sama. Situsnya HTML
biasa, jadi pencarian dan daftar episode jalan tanpa browser.

```sh
ani-id-cli-v3 one piece
ani-id-cli-v3 -q 720p -e 5-7 "one piece"
ani-id-cli-v3 -d -e 1 naruto
ani-id-cli-v3 -c
ani-id-cli-v3 --debug -e 1 naruto
```

Pasang di samping launcher default dan versi lainnya:

```sh
cp ani-id-cli-v3 ~/.local/bin/ani-id-cli-v3
chmod +x ~/.local/bin/ani-id-cli-v3
```

Kualitasnya `best`, `1080p`, `720p`, `480p`, dan `360p`. Situs menyediakan
playlist HLS dengan varian 480p/720p/1080p; `best` menyerahkan master playlist
ke player, sedangkan kualitas tetap memilih varian itu kalau ada. Mirror
`cepat` dicoba dulu, lalu mp4 dari Google, lalu gdplayer.

`-e` menerima nomor yang tampil di halaman anime, termasuk special seperti
`1004.5`. Riwayat disimpan terpisah di
`~/.local/state/ani-id-cli-v3/history`.

Untuk unduh, `yt-dlp` diutamakan. Kalau tidak ada, `ffmpeg` menyalin stream
HLS; kalau `ffmpeg` juga tidak ada, CLI memberi petunjuk instalasi.

## v4: mirainime.com

`ani-id-cli-v4` adalah sumber keempat, mengambil data dari
[mirainime.com](https://mirainime.com). Alur dan opsinya sama. Pencarian
memakai endpoint JSON live-search situs, dan daftar episode diambil per
halaman dari API JSON yang sama dengan player webnya.

```sh
ani-id-cli-v4 one piece
ani-id-cli-v4 -q 720p -e 5-7 "black clover season 2"
ani-id-cli-v4 -d -e 1 "chainsaw man movie"
ani-id-cli-v4 -c
ani-id-cli-v4 --debug -e 1 naruto
```

Pasang di samping launcher default dan versi lainnya:

```sh
cp ani-id-cli-v4 ~/.local/bin/ani-id-cli-v4
chmod +x ~/.local/bin/ani-id-cli-v4
```

Kualitasnya `best`, `1080p`, `720p`, `480p`, dan `360p`. mirainime menyediakan
satu stream HLS "auto" plus mirror mp4 per resolusi (720p/480p/360p, dan 1080p
untuk sebagian judul). `best` mengutamakan HLS lalu jatuh ke mp4 tertinggi;
kualitas tetap memilih mirror mp4 itu, lalu resolusi terdekat di bawahnya.
Endpoint stream dilindungi token yang terikat cookie, jadi CLI membuka halaman
embed dulu dan memakai sesinya. Header `Referer` wajib; CLI meneruskannya ke
`mpv`, `vlc`, `yt-dlp`, `ffmpeg`, dan `curl`.

Serial panjang diambil 52 episode per halaman, jadi permintaan pertama untuk
judul seperti One Piece butuh beberapa detik untuk mengambil semua halaman.
Riwayat disimpan terpisah di `~/.local/state/ani-id-cli-v4/history`.

Untuk unduh, `yt-dlp` diutamakan. Kalau tidak ada, `ffmpeg` menyalin stream
HLS; mp4 langsung memakai `curl` sebagai cadangan.

## v5: sokuja.uk

`ani-id-cli-v5` adalah sumber default, mengambil data dari
[sokuja.uk](https://x7.sokuja.uk). Alur dan opsinya sama.

```sh
ani-id-cli-v5 one piece
ani-id-cli-v5 -q 720p -e 5-7 "black clover season 2"
ani-id-cli-v5 -d -e 1 "chainsaw man"
ani-id-cli-v5 -c
ani-id-cli-v5 --debug -e 1 naruto
```

Installer memilihnya secara default. Pasang sendiri dengan `--version v5`
(atau `--version 5`), atau bersama semua sumber dengan `--version all`. Base
URL bisa diganti dengan `ANI_ID_BASE` (default `https://x7.sokuja.uk`).

Kualitasnya `best`, `1080p`, `720p`, `480p`, dan `360p`. Pencarian memakai API
JSON situs, dan halaman anime memuat daftar episode lengkap. Playback episode
mengambil mirror mp4 langsung dari API mirrors JSON. `best` memilih resolusi
tertinggi yang tersedia; kualitas tetap mencoba resolusi itu, lalu terdekat di
bawahnya, lalu yang tertinggi, dan memberi peringatan saat jatuh ke resolusi
lain. Kalau host mirror gagal, CLI mencoba URL yang sama di host lain dalam
entri `videoHostFallbackGroups` yang sama. Riwayat disimpan terpisah di
`~/.local/state/ani-id-cli-v5/history`. Untuk unduh, `yt-dlp` diutamakan dan
kalau tidak ada memakai `curl`.

## FAQ

<details>

- **Bisa ganti bahasa subtitle?** Sumber hanya menyediakan subtitle Indonesia.
  Toggle subtitle di player (mpv: tekan `v`).
- **Bisa nonton dub?** Tidak, sumber ini subtitle Indonesia.
- **Bisa pakai VLC?** Bisa: `--vlc` atau `ANI_ID_PLAYER=vlc`.
- **Bisa atur resolusi?** Bisa: `-q 720p`, `-q 480p`, `-q 360p`, atau `-q best`.
- **Cara download?** Pakai `-d`; file masuk ke folder kerja.
- **Ganti folder download?** Set `ANI_ID_DOWNLOAD_DIR`.
- **Download banyak episode?** `-d -e 1-12`.
- **Lanjut dari episode terakhir?** `-c`.
- **Riwayat disimpan di mana?** `~/.local/state/ani-id-cli/history`.
- **Kenapa playback di Termux gagal?** Pakai APK mpv/VLC, lihat bagian
  [Android (Termux)](#tier-1-linux-macos-android).

**Catatan:** semua fitur ada di `ani-id-cli --help`.

</details>

## Kontribusi

Pull request terbuka. Untuk bug atau permintaan fitur, buka
[issue](https://github.com/Zoltraak57/ani-id-cli/issues).

Sebelum mengirim PR, jalankan tes:

```sh
sh tests/run.sh
```

Tes tidak menyentuh jaringan; semua parser diuji dengan fixture HTML di
`tests/fixtures`.

## Lisensi

MIT. Lihat [LICENSE](LICENSE).

## Disclaimer

Proyek ini hanya alat bantu klien. Tidak ada video yang di-host di sini.
Seluruh konten berasal dari otakudesu.show, nimegami.id, anime-indo.lol,
mirainime.com, sokuja.uk, dan pihak ketiga; gunakan dengan bijak dan patuhi
hukum yang berlaku di wilayah Anda.
