# Everything for the released app in one step:
#   1. the private signing key (only the first time), with a strong random
#      password that is made here and never shown;
#   2. a backup folder with the key, to move to a USB stick;
#   3. the app file for 32-bit and 64-bit phones.
#   powershell -ExecutionPolicy Bypass -File make-app.ps1
param([string]$BackupFolder = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'D-Garments-Signing-Key-BACKUP'))
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$jks = 'android\release.jks'
$props = 'android\key.properties'

if ((Test-Path $jks) -and (Test-Path $props)) {
  Write-Host 'The signing key is already there; it is used again.' -ForegroundColor Green
} elseif ((Test-Path $jks) -or (Test-Path $props)) {
  throw 'Only one of the two key files is in the android folder. Put the other one back from your backup.'
} else {
  if ((Test-Path $BackupFolder) -and (Get-ChildItem $BackupFolder)) {
    throw "There is already a key in $BackupFolder. Copy its two files to the android folder instead of making a new key."
  }
  $letters = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789'
  $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
  $byte = New-Object byte[] 1
  $password = New-Object SecureString
  while ($password.Length -lt 32) {
    $rng.GetBytes($byte)
    # Skips the last values, so every letter has the same chance.
    if ($byte[0] -lt 256 - (256 % $letters.Length)) { $password.AppendChar($letters[$byte[0] % $letters.Length]) }
  }
  & .\android\make-signing-key.ps1 -Password $password
  if (-not (Test-Path $jks)) { throw 'The key was not made.' }
}

if (-not (Test-Path (Join-Path $BackupFolder 'release.jks'))) {
  New-Item -ItemType Directory -Force $BackupFolder | Out-Null
  Copy-Item $jks, $props $BackupFolder
}
foreach ($f in $jks, $props) {
  $copy = Join-Path $BackupFolder (Split-Path $f -Leaf)
  if (-not (Test-Path $copy) -or (Get-FileHash $f).Hash -ne (Get-FileHash $copy).Hash) { throw "The backup in $BackupFolder is not the same key. Check it before you go on." }
}

Write-Host ''
Write-Host 'Building the app. This takes a few minutes...'
& .\build-release.ps1
Write-Host ''
Write-Host "IMPORTANT: copy this folder to a USB stick or another safe place:" -ForegroundColor Yellow
Write-Host "   $BackupFolder"
Write-Host 'It holds the key AND its password. Never send it to anyone or put it on GitHub.'
