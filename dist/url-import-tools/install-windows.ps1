$ErrorActionPreference = "Stop"

function Test-Command {
  param([Parameter(Mandatory = $true)][string]$Name)
  return $null -ne (Get-Command $Name -ErrorAction SilentlyContinue)
}

function Add-UserPath {
  param([Parameter(Mandatory = $true)][string]$PathToAdd)
  $fullPath = [System.IO.Path]::GetFullPath($PathToAdd)
  if (-not (Test-Path $fullPath)) {
    return
  }
  $currentUserPath = [Environment]::GetEnvironmentVariable("Path", "User")
  $paths = @()
  if ($currentUserPath) {
    $paths = $currentUserPath -split ";"
  }
  if ($paths -notcontains $fullPath) {
    $nextPath = (($paths + $fullPath) | Where-Object { $_ }) -join ";"
    [Environment]::SetEnvironmentVariable("Path", $nextPath, "User")
  }
  if (($env:Path -split ";") -notcontains $fullPath) {
    $env:Path = "$env:Path;$fullPath"
  }
}

function Install-Uv {
  if (Test-Command "uvx") {
    Write-Host "uvx is already installed."
    return
  }

  if (Test-Command "winget") {
    try {
      Write-Host "Installing uv with winget..."
      winget install --exact --id Astral.Uv --accept-package-agreements --accept-source-agreements
    } catch {
      Write-Host "winget uv install failed, falling back to the official uv installer."
    }
  }

  if (-not (Test-Command "uvx")) {
    Write-Host "Installing uv with the official installer..."
    Invoke-RestMethod https://astral.sh/uv/install.ps1 | Invoke-Expression
    Add-UserPath "$env:USERPROFILE\.local\bin"
  }

  if (-not (Test-Command "uvx")) {
    throw "uvx was not found after installation. Open a new terminal and run this script again."
  }
}

function Install-Ffmpeg {
  if (Test-Command "ffmpeg") {
    Write-Host "ffmpeg is already installed."
    return
  }

  if (Test-Command "winget") {
    try {
      Write-Host "Installing ffmpeg with winget..."
      winget install --exact --id Gyan.FFmpeg --accept-package-agreements --accept-source-agreements
    } catch {
      Write-Host "winget ffmpeg install failed, falling back to a direct download."
    }
  }

  if (Test-Command "ffmpeg") {
    return
  }

  Write-Host "Downloading ffmpeg Windows build..."
  $toolsRoot = Join-Path $env:LOCALAPPDATA "SubForgeAI\Tools"
  $zipPath = Join-Path $toolsRoot "ffmpeg-release-essentials.zip"
  $extractRoot = Join-Path $toolsRoot "ffmpeg"
  New-Item -ItemType Directory -Force -Path $toolsRoot | Out-Null
  Remove-Item -Recurse -Force $extractRoot -ErrorAction SilentlyContinue
  Invoke-WebRequest "https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip" -OutFile $zipPath
  Expand-Archive -Force $zipPath -DestinationPath $extractRoot
  Remove-Item -Force $zipPath -ErrorAction SilentlyContinue

  $ffmpegExe = Get-ChildItem -Path $extractRoot -Recurse -Filter "ffmpeg.exe" | Select-Object -First 1
  if (-not $ffmpegExe) {
    throw "ffmpeg.exe was not found after extracting the archive."
  }

  Add-UserPath $ffmpegExe.DirectoryName
  if (-not (Test-Command "ffmpeg")) {
    throw "ffmpeg was installed but is not visible in this terminal. Open a new terminal and run: ffmpeg -version"
  }
}

Install-Uv
Install-Ffmpeg

Write-Host "Checking yt-dlp through uvx..."
uvx yt-dlp --version
Write-Host "Checking ffmpeg..."
ffmpeg -version | Select-Object -First 1
Write-Host "URL import tools are ready."
