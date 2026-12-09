#!/bin/sh
# Transmute installer - works on any Linux (any distro), macOS, Termux, and other
# Unix-like systems. It only needs Python 3.6+; ffmpeg is used for converting.
#
# Usage:  sh install.sh
set -eu

APP="transmute"
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

say()  { printf '%s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }

# ---------------------------------------------------------------- python
PY=""
for candidate in python3 python; do
    if command -v "$candidate" >/dev/null 2>&1 && \
       "$candidate" -c 'import sys; raise SystemExit(0 if sys.version_info >= (3, 6) else 1)' >/dev/null 2>&1; then
        PY=$(command -v "$candidate")
        break
    fi
done
if [ -z "$PY" ]; then
    warn "Python 3.6 or newer was not found. Install Python 3 and run this again."
    exit 1
fi

# --------------------------------------------------------------- bin dir
if [ -n "${XDG_BIN_HOME:-}" ]; then
    BIN_DIR="$XDG_BIN_HOME"
elif [ -n "${HOME:-}" ]; then
    BIN_DIR="$HOME/.local/bin"
else
    BIN_DIR="/usr/local/bin"
fi
DEST="$BIN_DIR/$APP"

mkdir -p "$BIN_DIR" 2>/dev/null || true
if [ ! -d "$BIN_DIR" ]; then
    DEST="/usr/local/bin/$APP"
    BIN_DIR="/usr/local/bin"
    warn "cannot create a per-user bin dir; trying $BIN_DIR (may need sudo)"
fi

# Copy and point the shebang at the Python that was actually found.
if ! {
    printf '#!/usr/bin/env %s\n' "$(basename "$PY")"
    sed '1d' "$SCRIPT_DIR/$APP"
} > "$DEST" 2>/dev/null; then
    warn "cannot write $DEST. Re-run with:  sudo sh install.sh"
    exit 1
fi
chmod 755 "$DEST" 2>/dev/null || true
say "Installed: $DEST"

# ----------------------------------------------------------------- PATH
case ":${PATH:-}:" in
    *":$BIN_DIR:"*) ;;
    *)
        warn "$BIN_DIR is not in your PATH."
        say  "Add it once, then reopen your terminal, e.g.:"
        say  "  echo 'export PATH=\"$BIN_DIR:\$PATH\"' >> ~/.profile"
        ;;
esac

# ---------------------------------------------------------------- ffmpeg
# Return "<needs_sudo>|<install command>" for the package manager we detect.
# The command is shown to the user and only run after they answer "yes".
ffmpeg_install_cmd() {
    if command -v dnf >/dev/null 2>&1; then
        printf 'yes|dnf install -y ffmpeg'
    elif command -v apt-get >/dev/null 2>&1; then
        printf 'yes|apt-get update && apt-get install -y ffmpeg'
    elif command -v pacman >/dev/null 2>&1; then
        printf 'yes|pacman -S --noconfirm ffmpeg'
    elif command -v zypper >/dev/null 2>&1; then
        printf 'yes|zypper --non-interactive install ffmpeg'
    elif command -v apk >/dev/null 2>&1; then
        printf 'yes|apk add --no-cache ffmpeg'
    elif command -v xbps-install >/dev/null 2>&1; then
        printf 'yes|xbps-install -Sy ffmpeg'
    elif command -v emerge >/dev/null 2>&1; then
        printf 'yes|emerge --ask=n media-video/ffmpeg'
    elif command -v nix-env >/dev/null 2>&1; then
        printf 'no|nix-env -iA nixpkgs.ffmpeg'
    elif command -v brew >/dev/null 2>&1; then
        printf 'no|brew install ffmpeg'
    elif command -v scoop >/dev/null 2>&1; then
        printf 'no|scoop install ffmpeg'
    elif command -v choco >/dev/null 2>&1; then
        printf 'yes|choco install ffmpeg -y'
    elif command -v winget >/dev/null 2>&1; then
        printf 'no|winget install --id Gyan.FFmpeg -e --accept-source-agreements'
    else
        printf 'no|'
    fi
}

if command -v ffmpeg >/dev/null 2>&1; then
    say "ffmpeg found: $(command -v ffmpeg)"
else
    warn "ffmpeg was not found, but transmute needs it to convert files."
    FF_INFO=$(ffmpeg_install_cmd)
    FF_SUDO=${FF_INFO%%|*}
    FF_CMD=${FF_INFO#*|}

    if [ -z "$FF_CMD" ]; then
        say "Install ffmpeg with your system's package manager, then run transmute."
        say "Downloads for every system: https://ffmpeg.org/download.html"
    else
        if [ "$FF_SUDO" = "yes" ]; then
            FF_SHOW="sudo $FF_CMD"
        else
            FF_SHOW="$FF_CMD"
        fi
        say ""
        say "Transmute can install ffmpeg for you automatically with:"
        say "    $FF_SHOW"
        say ""
        if [ -t 0 ] && [ -t 1 ]; then
            printf 'Do you want to install ffmpeg automatically now? [y/N] '
            answer=""
            read -r answer || answer=""
            case "$answer" in
                y|Y|yes|YES|Yes)
                    say "Installing ffmpeg..."
                    if [ "$FF_SUDO" = "yes" ] && [ "$(id -u)" -ne 0 ]; then
                        if command -v sudo >/dev/null 2>&1; then
                            sudo sh -c "$FF_CMD" || warn "automatic install failed (see the error above)."
                        else
                            warn "'sudo' was not found. Run this yourself:"
                            say "    $FF_CMD"
                        fi
                    else
                        sh -c "$FF_CMD" || warn "automatic install failed (see the error above)."
                    fi
                    ;;
                *)
                    say "Skipped. You can install it later with:"
                    say "    $FF_SHOW"
                    ;;
            esac
        else
            say "Not running interactively, so nothing was installed."
            say "Run this, then run transmute again:"
            say "    $FF_SHOW"
        fi

        if command -v ffmpeg >/dev/null 2>&1; then
            say "ffmpeg is ready: $(command -v ffmpeg)"
        else
            say ""
            say "ffmpeg is still not available. Install it with the command above,"
            say "then reopen your terminal and run transmute."
        fi
    fi
fi

# ------------------------------------------------------------- self test
say ""
if "$PY" "$DEST" --version >/dev/null 2>&1; then
    say "$("$PY" "$DEST" --version)"
else
    warn "self-test failed; run '$PY $DEST --version' to see the error."
fi
say "Try it:   $APP video.mp4 mp3"
say "Formats:  $APP --list"
