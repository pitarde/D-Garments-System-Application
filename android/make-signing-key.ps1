# Makes the private signing key of the released app - ONCE.
# It asks for a password, makes android\release.jks and android\key.properties
# (both ignored by Git) and shows the SHA-1 for Google sign-in.
param([SecureString]$Password, [string]$Folder = $PSScriptRoot)
$ErrorActionPreference = 'Stop'
$jks = Join-Path $Folder 'release.jks'
$props = Join-Path $Folder 'key.properties'
if ((Test-Path $jks) -or (Test-Path $props)) {
  Write-Host 'A signing key already exists here. Nothing was changed.' -ForegroundColor Yellow
  Write-Host 'Never replace it after the app was given to people: they could not update.'
  exit 1
}
$keytool = @("$env:JAVA_HOME\bin\keytool.exe", "$env:ProgramFiles\Android\Android Studio\jbr\bin\keytool.exe") |
  Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $keytool) { throw 'keytool was not found (Android Studio is needed).' }

function Get-Plain([SecureString]$s) { (New-Object System.Net.NetworkCredential('', $s)).Password }
if ($Password) { $plain = Get-Plain $Password }
else {
  Write-Host 'Choose a NEW password for the signing key: 12 or more letters and numbers.'
  Write-Host 'Nothing shows while you type. Write it down in a safe place first.'
  while ($true) {
    $plain = Get-Plain (Read-Host 'Password' -AsSecureString)
    if ($plain -cnotmatch '^[A-Za-z0-9]{12,64}$') { Write-Host 'Use 12 to 64 letters and numbers, no spaces or signs.' -ForegroundColor Yellow; continue }
    if ($plain -cne (Get-Plain (Read-Host 'Type it again' -AsSecureString))) { Write-Host 'Not the same. Try again.' -ForegroundColor Yellow; continue }
    break
  }
}
if ($plain -cnotmatch '^[A-Za-z0-9]{12,64}$') { throw 'The password needs 12 to 64 letters and numbers.' }

# Through the environment, so the password is not in the list of running programs.
$env:DG_KEY_PASS = $plain
$ErrorActionPreference = 'Continue'  # keytool writes normal messages as "errors"
try {
  & $keytool -genkeypair -keystore $jks -storetype PKCS12 -keyalg RSA -keysize 4096 -validity 10000 `
    -alias dgarments -dname "CN=Dina's Garments, C=PH" -storepass:env DG_KEY_PASS -keypass:env DG_KEY_PASS 2>$null
  if ($LASTEXITCODE -ne 0 -or -not (Test-Path $jks)) { throw 'The key could not be made.' }
  $text = "storeFile=../release.jks`nstorePassword=$plain`nkeyAlias=dgarments`nkeyPassword=$plain`n"
  [IO.File]::WriteAllText($props, $text, (New-Object Text.UTF8Encoding $false))
  $sha1 = (& $keytool -list -v -keystore $jks -alias dgarments -storepass:env DG_KEY_PASS 2>$null |
    Select-String 'SHA1:\s*(\S+)').Matches[0].Groups[1].Value
} finally { Remove-Item Env:DG_KEY_PASS -ErrorAction SilentlyContinue }

Write-Host ''
Write-Host 'Done. The signing key is ready.' -ForegroundColor Green
Write-Host ''
Write-Host '1. Copy these two files to a USB stick or another safe place OUTSIDE this PC:'
Write-Host "   $jks"
Write-Host "   $props   (it holds the password)"
Write-Host '   If they are lost, the app can never be updated again.'
Write-Host '2. For Google sign-in, copy this SHA-1 (it is not secret):'
Write-Host "   $sha1" -ForegroundColor Cyan
