# Build the Inno Setup installer from an existing Flutter Release output.
# Optional Authenticode: set WINDOWS_PFX_PATH + WINDOWS_PFX_PASSWORD (manual cert).
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path

$iscc = Get-Command iscc -ErrorAction SilentlyContinue
if (-not $iscc) {
  foreach ($cand in @("$env:ProgramFiles\Inno Setup 6\ISCC.exe", "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe")) {
    if (Test-Path $cand) { $iscc = Get-Item $cand; break }
  }
}
if (-not $iscc) { throw 'ISCC.exe not found. Install Inno Setup 6: choco install innosetup' }

$iss = Join-Path $root 'tools/installer/solace.iss'
& $iscc.Source $iss
if ($LASTEXITCODE -ne 0) { throw "Inno Setup compile failed ($LASTEXITCODE)" }

$outDir = Join-Path $root 'apps/mobile/build/windows-local'
$setup = Get-ChildItem (Join-Path $outDir 'Solace-Setup-*.exe') | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $setup) { throw 'Installer output not found' }

if ($env:WINDOWS_PFX_PATH -and (Test-Path $env:WINDOWS_PFX_PATH)) {
  $signtool = Get-Command signtool -ErrorAction SilentlyContinue
  if (-not $signtool) { throw 'signtool not found (Windows SDK) — cannot Authenticode-sign' }
  & $signtool.Source sign /fd SHA256 /f $env:WINDOWS_PFX_PATH "/p:$env:WINDOWS_PFX_PASSWORD" $setup.FullName
  if ($LASTEXITCODE -ne 0) { throw 'Authenticode signing failed' }
  & $signtool.Source verify /pa $setup.FullName
  if ($LASTEXITCODE -ne 0) { throw 'Authenticode verification failed' }
} else {
  Write-Warning 'Unsigned build (no WINDOWS_PFX_PATH). SmartScreen will warn users.'
}

$hash = (Get-FileHash $setup.FullName -Algorithm SHA256).Hash.ToLower()
"$hash  $($setup.Name)" | Set-Content "$($setup.FullName).sha256"
Write-Host "Built: $($setup.FullName) SHA256: $hash"
