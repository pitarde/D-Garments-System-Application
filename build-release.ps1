# Builds the app people download: ONE file for 32-bit and 64-bit phones,
# signed with the private key. Checks it before it says "ready".
#   powershell -ExecutionPolicy Bypass -File build-release.ps1
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (-not (Test-Path 'android\key.properties')) { throw 'Make the signing key first: android\make-signing-key.ps1 (see README.md).' }
if (-not (Test-Path 'env.json')) { throw 'env.json is missing (see README.md).' }
$flutter = (Get-Command flutter -ErrorAction SilentlyContinue).Source
if (-not $flutter) { $flutter = "$env:USERPROFILE\develop\flutter\bin\flutter.bat" }
$ErrorActionPreference = 'Continue'
& $flutter build apk --release --target-platform android-arm,android-arm64 --dart-define-from-file=env.json
if ($LASTEXITCODE -ne 0) { throw 'The build failed.' }
$ErrorActionPreference = 'Stop'
$apk = 'build\app\outputs\flutter-apk\app-release.apk'

Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [IO.Compression.ZipFile]::OpenRead((Resolve-Path $apk))
$kinds = $zip.Entries.FullName | Where-Object { $_ -match '^lib/([^/]+)/libapp\.so$' } | ForEach-Object { $_.Split('/')[1] }
$zip.Dispose()
foreach ($k in 'armeabi-v7a', 'arm64-v8a') { if ($kinds -notcontains $k) { throw "The file has no $k version." } }

$signer = Get-ChildItem "$env:LOCALAPPDATA\Android\Sdk\build-tools" -Recurse -Filter apksigner.bat | Sort-Object FullName | Select-Object -Last 1
if (-not $signer) { throw 'apksigner was not found (Android SDK build-tools).' }
$ErrorActionPreference = 'Continue'  # Java prints harmless warnings
$info = & $signer.FullName verify --print-certs $apk 2>$null
if ($LASTEXITCODE -ne 0 -or ($info -match 'CN=Android Debug')) { throw 'The file is not signed with your private key.' }

New-Item -ItemType Directory -Force 'release' | Out-Null
Copy-Item $apk 'release\dinas-garments.apk' -Force
Write-Host ''
Write-Host "Ready: $(Resolve-Path 'release\dinas-garments.apk')" -ForegroundColor Green
Write-Host 'One file for 32-bit and 64-bit phones, signed with your key.'
