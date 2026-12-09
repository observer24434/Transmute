# Transmute

**A tiny, fast media file converter for the command line.**
One command to change a file's format:

```sh
transmute video.mp4 mp3
```

Everything runs **100% locally** through [ffmpeg](https://ffmpeg.org/): no uploads, no accounts, no telemetry, and no internet needed once installed. It has no desktop dependency, so it behaves the same on Wayland, X11, a TTY, over SSH, in a container, or on a headless server. It also runs on macOS and Windows.

> **Note:** Most of this project was written with the help of AI.

---

## Table of contents

- [Features](#features)
- [Quick install (one copy-paste)](#quick-install-one-copy-paste)
- [Usage](#usage)
- [Supported formats](#supported-formats)
- [How it works](#how-it-works)
- [Troubleshooting](#troubleshooting)
- [Uninstall](#uninstall)
- [License](#license)

---

## Features

- **One command:** `transmute INPUT FORMAT`
- Video → audio (`mp4 → mp3`), audio → audio, video → video, and images
- **Batch convert** a whole folder, optionally recursive
- Asks after each conversion whether to **delete the original or keep both**
- **Safe by design:** writes to a temp file and replaces atomically, so a failed conversion never leaves a broken file or damages an existing output
- Detects which encoders your ffmpeg build has and picks working ones, so it also works with cut-down `ffmpeg-free` packages
- Handles filenames with spaces and unicode
- No third-party Python dependencies (standard library only)

---

## Quick install (one copy-paste)

Each block below installs **ffmpeg (if missing) and Transmute together**. Copy the whole block, paste it into your terminal, done.

**Requirements:** Python 3.6+ and `git`. Everything else is handled for you.

### Linux

Auto-detects your package manager (apt, dnf, pacman, zypper, apk, xbps):

```sh
{ command -v ffmpeg >/dev/null 2>&1 || {
    if   command -v apt      >/dev/null 2>&1; then sudo apt update && sudo apt install -y ffmpeg
    elif command -v dnf      >/dev/null 2>&1; then sudo dnf install -y ffmpeg
    elif command -v pacman   >/dev/null 2>&1; then sudo pacman -S --noconfirm ffmpeg
    elif command -v zypper   >/dev/null 2>&1; then sudo zypper install -y ffmpeg
    elif command -v apk      >/dev/null 2>&1; then sudo apk add ffmpeg
    elif command -v xbps-install >/dev/null 2>&1; then sudo xbps-install -Sy ffmpeg
    else echo "Install ffmpeg manually, then re-run."; false; fi
  }
} && git clone https://github.com/observer24434/Transmute.git \
  && cd Transmute && sh install.sh
```

### macOS

```sh
brew install ffmpeg git \
  && git clone https://github.com/observer24434/Transmute.git \
  && cd Transmute && sh install.sh
```

### Windows (PowerShell)

```powershell
winget install Gyan.FFmpeg; winget install Git.Git; `
git clone https://github.com/observer24434/Transmute.git; `
cd Transmute; `
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Open a **new** terminal afterwards so the updated `PATH` is picked up.

### Termux (Android)

```sh
pkg install -y ffmpeg python git \
  && git clone https://github.com/observer24434/Transmute.git \
  && cd Transmute && sh install.sh
```

### What the installer does

- **Linux / macOS / Termux:** copies `transmute` into `~/.local/bin` (or `$XDG_BIN_HOME`) and makes it executable.
  If `~/.local/bin` is not on your `PATH`, add it once:
  ```sh
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.profile
  ```
- **Windows:** installs into `%LOCALAPPDATA%\Programs\Transmute` and adds it to your user `PATH`.

### Manual install

If you prefer to do it by hand: install ffmpeg with your package manager (or from <https://ffmpeg.org/download.html>), then copy the `transmute` file anywhere on your `PATH` and run `chmod +x transmute`.

<details>
<summary>ffmpeg install commands for other package managers</summary>

| System | Command |
| --- | --- |
| Fedora / RHEL | `sudo dnf install ffmpeg` (enable RPM Fusion for full codecs) |
| Debian / Ubuntu | `sudo apt install ffmpeg` |
| Arch / Manjaro | `sudo pacman -S ffmpeg` |
| openSUSE | `sudo zypper install ffmpeg` (Packman for full codecs) |
| Alpine | `sudo apk add ffmpeg` |
| Void | `sudo xbps-install -S ffmpeg` |
| Gentoo | `sudo emerge media-video/ffmpeg` |
| Nix / NixOS | `nix-env -iA nixpkgs.ffmpeg` |
| macOS | `brew install ffmpeg` |
| Windows | `winget install Gyan.FFmpeg` |

</details>

---

## Usage

The syntax is the same on every system:

```sh
transmute INPUT FORMAT [options]
```

`INPUT` is a file **or a folder**. `FORMAT` is the target extension (`mp3`, `mp4`, `wav`, `flac`, `ogg`, `mkv`, `gif`, `png`, …).

### Examples

```sh
transmute video.mp4 mp3              # extract audio from a video
transmute song.wav flac              # lossless audio
transmute movie.mkv mp4              # remux/convert video
transmute clip.mp4 gif               # video to animated gif
transmute photo.png jpg              # image to image
transmute ./videos mp3               # convert every media file in a folder
transmute ./videos mp3 -r            # ...including sub-folders
transmute movie.mp4 mp3 -o out.mp3   # choose the output name
transmute movie.mp4 mp3 -b 192k      # set the audio bitrate
transmute --list                     # show supported target formats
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

In an interactive terminal, Transmute asks after each conversion:

```
transmute: Remove the original file 'video.mp4'? [y/N]
```

- Press `y` to delete the original, or Enter / `n` to **keep both**.
- Use `-d` to always delete, `-k` to always keep (no question asked).
- In scripts and other non-interactive use, the original is **kept** unless you pass `-d`.

---

## Supported formats

Anything your ffmpeg can write will work. The built-in list used for shortcuts and behaviour:

| Type | Formats |
| --- | --- |
| **Audio** | `mp3 wav flac ogg oga opus m4a aac wma aiff alac ac3 au amr wv ape caf mka mp2` |
| **Video** | `mp4 mkv webm avi mov m4v flv wmv mpg mpeg ts 3gp ogv gif mts vob asf 3g2` |
| **Image** | `png jpg jpeg webp bmp tif tiff avif heic jxl` |

Run `transmute --list` to see the current lists.

---

## How it works

Transmute is a thin, careful wrapper around `ffmpeg`:

- **Audio target:** drops video and maps the first audio stream (`-vn -map 0:a:0?`).
- **Video target:** maps the first video and audio streams.
- **GIF target:** no audio.
- **Image target:** takes a single frame.
- **Codec choice:** picked from the encoders your ffmpeg actually reports (`ffmpeg -encoders`), falling back to widely available ones so minimal builds still work.
- **Safe writes:** output goes to `name.ext.part.ext` and is renamed to the final name only on success.

---

## Troubleshooting

| Problem | Fix |
| --- | --- |
| `ffmpeg: command not found` | Re-run the [quick install](#quick-install-one-copy-paste) block for your system, or install ffmpeg manually. |
| `command not found: transmute` | `~/.local/bin` is not on your `PATH`. See [What the installer does](#what-the-installer-does). On Windows, open a new terminal. |
| `Unknown encoder 'libx264'`, or MP4/MP3 fails on Fedora | The default `ffmpeg-free` lacks some codecs. Enable [RPM Fusion](https://rpmfusion.org/) and install the full build. Transmute falls back to other encoders when it can. |
| A conversion failed | Your original file is untouched and no partial file is left behind. |

---

## Uninstall

**Linux / macOS / Termux**

```sh
rm -f ~/.local/bin/transmute
```

**Windows (PowerShell)**

```powershell
Remove-Item -Recurse -Force "$env:LOCALAPPDATA\Programs\Transmute"
```

Then remove that folder from your user `PATH` (Settings → System → About → Advanced system settings → Environment Variables).

---

## License

[MIT](LICENSE) © 2026 observer24434
