# Transmute

# Note: Most of the work was done using **AI**

A tiny, fast **media file converter for the command line**. Change a file's format
with one command — `transmute video.mp4 mp3`, `transmute song.wav flac`,
`transmute movie.mkv mp4`, and much more.

Everything runs **100% locally** through [ffmpeg](https://ffmpeg.org/): no uploads,
no accounts, no telemetry, and **no internet needed** after ffmpeg is installed.

It has **no graphical/desktop dependency at all** — it never touches Wayland or X11,
so it works identically on Wayland, X11, a TTY, over SSH, in a container or on a
headless server. It also runs on macOS and Windows.

---

## Features

- One command: `transmute INPUT FORMAT`
- Convert **video → audio** (e.g. `mp4 → mp3`), audio → audio, video → video, images
- **Batch convert** a whole folder (optionally recursive)
- Asks after each conversion whether to **delete the original or keep both**
- Writes to a temp file and replaces atomically — **a failed conversion never leaves a
  broken file** and never damages an existing output
- Detects which encoders your ffmpeg build has and picks working ones, so it also
  works with the cut‑down `ffmpeg-free` packages some distros ship
- Handles filenames with spaces and unicode
- Zero Python third‑party dependencies (standard library only)

---

## Requirements

- **Python 3.6+**
- **ffmpeg** on your `PATH` — install it using the section for your system below

You can install ffmpeg manually with the commands below, or let `sh install.sh`
offer to install it automatically for you.

---

## Linux

Install ffmpeg with your distro's package manager:

| Distro | Command |
| --- | --- |
| Fedora / RHEL | `sudo dnf install ffmpeg` (RPM Fusion for full codecs) |
| Debian / Ubuntu | `sudo apt install ffmpeg` |
| Arch / Manjaro | `sudo pacman -S ffmpeg` |
| openSUSE | `sudo zypper install ffmpeg` (Packman for full codecs) |
| Alpine | `sudo apk add ffmpeg` |
| Void | `sudo xbps-install -S ffmpeg` |
| Gentoo | `sudo emerge media-video/ffmpeg` |
| Nix / NixOS | `nix-env -iA nixpkgs.ffmpeg` |

---

## Windows

Install ffmpeg with winget:

```powershell
winget install Gyan.FFmpeg
```

Or download a prebuilt build from <https://ffmpeg.org/download.html> and add its
`bin` folder to your `PATH`.

---

## macOS

Install ffmpeg with Homebrew:

```sh
brew install ffmpeg
```

Or download a prebuilt build from <https://ffmpeg.org/download.html> and add its
`bin` folder to your `PATH`.

---

## Install

### Linux / macOS / Termux (recommended)

```sh
git clone https://github.com/observer24434/Transmute.git
cd Transmute
sh install.sh
```

This copies the `transmute` command into `~/.local/bin` (or `$XDG_BIN_HOME`), makes it
executable, and checks for ffmpeg (offering to install it if it is missing).

If `~/.local/bin` is not on your `PATH`, add it once:

```sh
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.profile
```

Then the installed command is **`transmute`**. Convert a file like this:

```sh
transmute video.mp4 mp3
```

### Windows

Windows gets a real `transmute` command too. In **PowerShell**, from the project
folder, run:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

(or just double-click **`install.cmd`**). This installs the command into
`%LOCALAPPDATA%\Programs\Transmute` and adds it to your **user `PATH`**, so you can
call `transmute` from any folder:

```powershell
transmute video.mp4 mp3
```

Open a **new** terminal after installing so the updated `PATH` is picked up.
If `ffmpeg` is missing, the installer offers to install it with `winget`.

### Manual install (Linux / macOS)

Copy the `transmute` file anywhere on your `PATH` and make it executable:

```sh
chmod +x transmute
```

---

## Usage

After installing, the command is **`transmute`**, and the syntax is the same on
every system:

```sh
transmute INPUT FORMAT [options]
```

`INPUT` is a file **or a folder**. `FORMAT` is the target extension (`mp3`, `mp4`,
`wav`, `flac`, `ogg`, `mkv`, `gif`, `png`, …).

### How to run it

**Linux**

```sh
transmute video.mp4 mp3
```

**macOS**

```sh
transmute video.mp4 mp3
```

**Windows** (after running `install.ps1`)

```powershell
transmute video.mp4 mp3
```

### Examples

```sh
transmute video.mp4 mp3            # extract audio from a video
transmute song.wav flac            # lossless audio
transmute movie.mkv mp4            # remux/convert video
transmute clip.mp4 gif             # video to animated gif
transmute photo.png jpg            # image to image
transmute ./videos mp3             # convert every media file in a folder
transmute ./videos mp3 -r          # ...including sub-folders
transmute movie.mp4 mp3 -o out.mp3 # choose the output name
transmute movie.mp4 mp3 -b 192k    # set the audio bitrate
transmute --list                   # show supported target formats
```

### Options

| Option | Meaning |
| --- | --- |
| `-o, --output FILE` | Output file name (single input only) |
| `-b, --bitrate RATE` | Audio bitrate, e.g. `192k` |
| `-y, --overwrite` | Overwrite existing output files without asking |
| `-n, --no-overwrite` | Never overwrite; skip files that already exist |
| `-r, --recursive` | Recurse into sub-folders |
| `-d, --delete-original` | Delete the original after a successful conversion |
| `-k, --keep-original` | Always keep both files (never ask) |
| `--dry-run` | Print the ffmpeg command(s) instead of converting |
| `--list` | List known target formats |
| `-h, --help` | Show help |
| `--version` | Show version |

### Keep or delete the original?

After converting in an interactive terminal, **Transmute asks**:

```
transmute: Remove the original file 'video.mp4'? [y/N]
```

- Answer `y` to delete the old file, or press Enter / `n` to **keep both**.
- Use `-d` to always delete, `-k` to always keep (no question).
- In scripts / non-interactive use it defaults to **keeping** the original unless `-d`
  is passed.

---

## Supported formats

Anything your ffmpeg can write works. The built-in list used for shortcuts and for
choosing the right behaviour includes:

- **Audio:** `mp3 wav flac ogg oga opus m4a aac wma aiff alac ac3 au amr wv ape caf mka mp2`
- **Video:** `mp4 mkv webm avi mov m4v flv wmv mpg mpeg ts 3gp ogv gif mts vob asf 3g2`
- **Image:** `png jpg jpeg webp bmp tif tiff avif heic jxl`

Run `transmute --list` at any time to see the current lists.

---

## How it works

Transmute is a thin, careful wrapper around `ffmpeg`:

- **Audio target** → drops video and maps the first audio stream (`-vn -map 0:a:0?`).
- **Video target** → maps the first video and audio streams.
- **GIF target** → no audio.
- **Image target** → takes a single frame.
- Codecs are chosen from the encoders your ffmpeg actually reports (`ffmpeg -encoders`),
  falling back to widely available ones so it still works on minimal builds.
- Output is written to `name.ext.part.ext` and then atomically renamed to the final
  name only on success.

---

## Troubleshooting

- **`ffmpeg: command not found`** → install ffmpeg (see the Linux, Windows or macOS section above).
- **`Unknown encoder 'libx264'` / MP4 or MP3 fails on Fedora** → the default
  `ffmpeg-free` lacks some codecs. Install the full build from RPM Fusion:
  `sudo dnf install ffmpeg` after enabling RPM Fusion. Transmute automatically falls
  back to other encoders when it can.
- **`command not found: transmute`** → `~/.local/bin` is not on your `PATH` (see Install).
- **A conversion failed** → the original file is untouched and no partial file is left
  behind.

---

## Uninstall

```sh
rm -f ~/.local/bin/transmute
```

---

## License

[MIT](LICENSE) © 2026 observer24434
