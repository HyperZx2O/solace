# Local Windows build + package. Runs only on a Windows host; never uploads.
[CmdletBinding()]
param(
  [string]$ApiBaseUrl = $env:API_BASE_URL,
  [ValidateSet('dev','staging','prod')][string]$AppEnv = 'prod',
  [switch]$Debug,
  [switch]$SkipTests
)
$ErrorActionPreference = 'Stop'

function Invoke-Checked([string]$Name, [scriptblock]$Cmd) {
  Write-Host "== $Name =="
  & $Cmd
  if ($LASTEXITCODE -ne 0) { throw "$Name failed with exit code $LASTEXITCODE" }
}

if ($env:OS -ne 'Windows_NT') {
  throw 'This script must run on Windows (Visual Studio 2022 C++ tools required).'
}
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  throw 'flutter not on PATH. Install Flutter 3.47.9 and retry.'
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

$root = (Resolve-Path "$PSScriptRoot/..").Path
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
  $buildArgs += '--dart-define=DEMO_MODE=false'
  if ($ApiBaseUrl) { $buildArgs += "--dart-define=API_BASE_URL=$ApiBaseUrl" }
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
