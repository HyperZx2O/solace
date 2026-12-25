# Local Windows build + package. Runs only on a Windows host; never uploads.
# No [CmdletBinding()]: it reserves -Debug as a common parameter and clashes
# with our own -Debug switch.
param(
  [string]$ApiBaseUrl = $env:API_BASE_URL,
  [ValidateSet('dev','staging','prod')][string]$AppEnv = 'prod',
  [switch]$Debug,
  [switch]$SkipTests
)
$ErrorActionPreference = 'Stop'

function Find-Flutter {
  $cmd = Get-Command flutter -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }
  $candidates = @()
  if ($env:FLUTTER_ROOT) { $candidates += Join-Path $env:FLUTTER_ROOT 'bin/flutter.bat' }
  $candidates += @(
    'C:\src\flutter\bin\flutter.bat',
    'C:\flutter\bin\flutter.bat',
    'C:\tools\flutter\bin\flutter.bat',
    (Join-Path $env:LOCALAPPDATA 'flutter\bin\flutter.bat')
  )
  if ($env:USERPROFILE) {
    foreach ($dir in Get-ChildItem -Path $env:USERPROFILE -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'flutter' }) {
      $candidates += (Join-Path $dir.FullName 'bin/flutter.bat')
      $candidates += (Join-Path $dir.FullName 'flutter/bin/flutter.bat')
    }
  }
  foreach ($c in $candidates) {
    if ($c -and (Test-Path $c)) { return (Resolve-Path $c).Path }
  }
  return $null
}

function Invoke-Checked([string]$Name, [scriptblock]$Cmd) {
  Write-Host "== $Name =="
  & $Cmd
  if ($LASTEXITCODE -ne 0) { throw "$Name failed with exit code $LASTEXITCODE" }
}

if ($env:OS -ne 'Windows_NT') {
  throw 'This script must run on Windows (Visual Studio 2022 C++ tools required).'
}

$flutterBin = Find-Flutter
if (-not $flutterBin) {
  throw 'flutter not found on PATH, FLUTTER_ROOT, or standard locations. Install Flutter 3.47.9 or set FLUTTER_ROOT and retry.'
}
$env:PATH = "$(Split-Path $flutterBin -Parent);$env:PATH"
Write-Host "Flutter: $flutterBin"

$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio/Installer/vswhere.exe'
if (Test-Path $vswhere) {
  $vsPath = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
  if ($vsPath -and -not (Get-ChildItem (Join-Path $vsPath 'VC/Tools/MSVC/*/atlmfc/include/atlbase.h') -ErrorAction SilentlyContinue)) {
    throw 'Visual Studio C++ ATL headers (atlbase.h) not found. Add component Microsoft.VisualStudio.Component.VC.ATL (needed by flutter_local_notifications_windows).'
  }
}

if (-not $env:OPENSSL_ROOT_DIR) {
  $env:OPENSSL_ROOT_DIR = 'C:\Program Files\OpenSSL-Win64'
}
if (-not (Test-Path "$env:OPENSSL_ROOT_DIR\include\openssl\ssl.h")) {
  throw "OpenSSL headers not found under $env:OPENSSL_ROOT_DIR. Run: choco install openssl"
}

if (-not $Debug -and ($null -eq $ApiBaseUrl -or $ApiBaseUrl -notlike 'https://*')) {
  throw 'Release build requires -ApiBaseUrl https://... (or $env:API_BASE_URL).'
}

# Debug without an API URL must still launch: use offline demo mode.
$demoDebug = $Debug -and [string]::IsNullOrWhiteSpace($ApiBaseUrl)
if ($demoDebug) {
  Write-Warning 'No -ApiBaseUrl: building debug in offline demo mode (APP_ENV=dev, DEMO_MODE=true).'
  $ApiBaseUrl = 'https://example.invalid'
  $AppEnv = 'dev'
}

$root = (Resolve-Path "$PSScriptRoot/..").Path
if (-not $Debug) {
  Write-Host '== release approvals =='
  & python3 (Join-Path $root 'tools/security/check_release_approvals.py')
  if ($LASTEXITCODE -ne 0) { throw 'Release approvals pending (see apps/mobile/release-approvals.json)' }
}
$mobile = Join-Path $root 'apps/mobile'
Push-Location $mobile
try {
  Invoke-Checked 'pub get' { flutter pub get }
  Invoke-Checked 'analyze' { flutter analyze }
  if (-not $SkipTests) {
    Invoke-Checked 'test' { flutter test }
  }

  $mode = if ($Debug) { '--debug' } else { '--release' }
  $buildArgs = @('build', 'windows', $mode)
  $buildArgs += "--dart-define=APP_ENV=$AppEnv"
  $buildArgs += "--dart-define=DEMO_MODE=$(if ($demoDebug) {'true'} else {'false'})"
  $buildArgs += "--dart-define=API_BASE_URL=$ApiBaseUrl"
  Invoke-Checked "build windows $mode" { flutter @buildArgs }

  $outDir = Join-Path $mobile "build/windows/x64/runner/$(if ($Debug) {'Debug'} else {'Release'})"
  if (-not (Test-Path (Join-Path $outDir 'solace.exe'))) {
    throw "Windows release executable not found under $outDir"
  }
  $pkgDir = Join-Path $mobile 'build/windows-local'
  New-Item -ItemType Directory -Force $pkgDir | Out-Null
  $zipName = "Solace-windows-$(if ($Debug) {'debug'} else {'release'}).zip"
  $zipPath = Join-Path $pkgDir $zipName
  Compress-Archive -Path "$outDir/*" -DestinationPath $zipPath -Force
  $hash = (Get-FileHash $zipPath -Algorithm SHA256).Hash.ToLower()
  "$hash  $zipName" | Set-Content "$zipPath.sha256"
  Write-Host "Built: $zipPath"
  Write-Host "SHA256: $hash"
} finally {
  Pop-Location
}
