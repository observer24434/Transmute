# Transmute installer for Windows (PowerShell).
#
# Installs a `transmute` command into %LOCALAPPDATA%\Programs\Transmute and adds it
# to your user PATH so you can run it from ANY folder. Needs Python 3.6+; ffmpeg
# is offered automatically through winget.
#
# Run it from PowerShell in this folder:
#   powershell -ExecutionPolicy Bypass -File .\install.ps1
# or double-click install.cmd
$ErrorActionPreference = "Stop"

$Here       = Split-Path -Parent $MyInvocation.MyCommand.Path
$Src        = Join-Path $Here "transmute"
$InstallDir = Join-Path $env:LOCALAPPDATA "Programs\Transmute"

function Say($m)  { Write-Host $m }
function Warn($m) { Write-Host "warning: $m" -ForegroundColor Yellow }

# --- find Python 3.6+ -------------------------------------------------------
$PyLauncher = $null
$PyPrefix   = @()
if (Get-Command py -ErrorAction SilentlyContinue) {
    $PyLauncher = "py"; $PyPrefix = @("-3")
} elseif (Get-Command python -ErrorAction SilentlyContinue) {
    $PyLauncher = "python"; $PyPrefix = @()
} elseif (Get-Command python3 -ErrorAction SilentlyContinue) {
    $PyLauncher = "python3"; $PyPrefix = @()
}

if (-not $PyLauncher) {
    Warn "Python 3.6 or newer was not found."
    Say  "Install it from https://www.python.org/downloads/ and run this again"
    Say  "(tick 'Add Python to PATH' in the installer)."
    exit 1
}

$checkArgs = $PyPrefix + @("-c", "import sys; sys.exit(0 if sys.version_info >= (3, 6) else 1)")
& $PyLauncher @checkArgs *> $null
if ($LASTEXITCODE -ne 0) {
    Warn "'$PyLauncher' is older than Python 3.6. Install a newer Python and try again."
    exit 1
}
Say "Python found: $PyLauncher $($PyPrefix -join ' ')"

# --- install the script -----------------------------------------------------
if (-not (Test-Path $Src)) {
    Warn "cannot find the 'transmute' script next to this installer."
    exit 1
}
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
$Target = Join-Path $InstallDir "transmute.py"
Copy-Item -Force $Src $Target

# A .cmd shim makes `transmute` work as a normal command in cmd and PowerShell.
$CmdPath      = Join-Path $InstallDir "transmute.cmd"
$launcherLine = ($PyPrefix + @("`"$Target`"", "%*")) -join " "
$shim = @"
@echo off
$PyLauncher $launcherLine
"@
Set-Content -Path $CmdPath -Value $shim -Encoding ASCII
Say "Installed: $CmdPath"

# --- add the install folder to the user PATH -------------------------------
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (-not $userPath) { $userPath = "" }
$parts = @($userPath -split ';' | Where-Object { $_ -ne "" })
if ($parts -notcontains $InstallDir) {
    [Environment]::SetEnvironmentVariable("Path", (($parts + $InstallDir) -join ';'), "User")
    Say "Added to your PATH: $InstallDir"
} else {
    Say "Already on your PATH: $InstallDir"
}
$env:Path = $env:Path.TrimEnd([char]';') + ';' + $InstallDir

# --- ffmpeg -----------------------------------------------------------------
if (Get-Command ffmpeg -ErrorAction SilentlyContinue) {
    Say "ffmpeg found: $((Get-Command ffmpeg).Source)"
} else {
    Warn "ffmpeg was not found, but Transmute needs it to convert files."
    $winget = Get-Command winget -ErrorAction SilentlyContinue
    if ($winget) {
        Say ""
        Say "Transmute can install ffmpeg for you automatically with:"
        Say "    winget install --id Gyan.FFmpeg -e --accept-source-agreements"
        Say ""
        if (-not [Console]::IsInputRedirected) {
            $answer = Read-Host "Do you want to install ffmpeg automatically now? [y/N]"
            if ($answer -match '(?i)^(y|yes)$') {
                Say "Installing ffmpeg..."
                winget install --id Gyan.FFmpeg -e --accept-source-agreements
                if ($LASTEXITCODE -ne 0) {
                    Warn "automatic install failed (see the error above)."
                }
                $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
                            [Environment]::GetEnvironmentVariable("Path", "User")
            } else {
                Say "Skipped. Install it later with:"
                Say "    winget install --id Gyan.FFmpeg -e --accept-source-agreements"
            }
        } else {
            Say "Not running interactively, so nothing was installed. Run the command above."
        }
    } else {
        Say "Install ffmpeg, then run Transmute again. Options:"
        Say "    winget install --id Gyan.FFmpeg -e --accept-source-agreements"
        Say "    or a build from https://ffmpeg.org/download.html (add its bin folder to PATH)"
    }
}

# --- self test --------------------------------------------------------------
Say ""
& $CmdPath --version
if ($LASTEXITCODE -ne 0) {
    Warn "self-test failed; open a new terminal and run 'transmute --version' to see the error."
}
Say ""
Say "Open a NEW terminal so PATH changes take effect, then try:"
Say "    transmute video.mp4 mp3"
Say "Formats:  transmute --list"
