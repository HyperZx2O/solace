# Register the local `solace://` protocol for OAuth callbacks on this Windows machine.
# Run once after choosing an absolute Solace executable path. No upload.
[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)]
  [string]$Executable
)
$ErrorActionPreference = 'Stop'

if ($env:OS -ne 'Windows_NT') {
  throw 'This script must run on Windows.'
}
if (-not (Test-Path $Executable)) {
  throw "Executable not found: $Executable"
}
$exe = (Resolve-Path $Executable).Path
$root = 'HKCU:\Software\Classes\solace'
New-Item -Path $root -Force | Out-Null
New-ItemProperty -Path $root -Name 'URL Protocol' -PropertyType String -Value '' -Force | Out-Null
$command = Join-Path $root 'shell\open\command'
New-Item -Path $command -Force | Out-Null
Set-Item -Path $command -Value ('"{0}" "%1"' -f $exe)
Write-Host "Registered solace:// -> $exe"
