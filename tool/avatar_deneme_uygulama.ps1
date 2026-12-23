# Çevrimiçi uygulamayı Android öykünücüsünde açar (B6 denemesi). Önce
# avatar_deneme_sunucu.ps1 ayrı bir pencerede çalışıyor olmalı.
#
# Kullanım: powershell -ExecutionPolicy Bypass -File C:\ilim_yolu\tool\avatar_deneme_uygulama.ps1

$ErrorActionPreference = 'Stop'

if (-not $env:PUB_CACHE) { $env:PUB_CACHE = 'C:\pub-cache' }
$tokenFile = 'C:\ilim-gizli\dev-token.txt'
if (-not (Test-Path $tokenFile)) { throw 'Belirteç yok: önce sunucu betiğini çalıştırın.' }
$token = (Get-Content $tokenFile -Raw).Trim()

function Get-Emulator {
  $json = (flutter devices --machine | Out-String)
  ($json.Substring($json.IndexOf('[')) | ConvertFrom-Json) |
    Where-Object { $_.emulator -and $_.targetPlatform -like 'android*' } |
    Select-Object -First 1
}

$device = Get-Emulator
if (-not $device) {
  Write-Host 'Öykünücü açılıyor, birkaç dakika sürebilir...'
  flutter emulators --launch Medium_Phone_API_37.0
  for ($i = 0; $i -lt 60 -and -not $device; $i++) {
    Start-Sleep -Seconds 5
    $device = Get-Emulator
  }
}
if (-not $device) { throw 'Öykünücü bulunamadı.' }

Push-Location (Join-Path $PSScriptRoot '..\apps\ilim_yolu')
try {
  # 10.0.2.2: öykünücüden bu bilgisayar.
  flutter run -d $device.id -t lib/main_online.dart `
    --dart-define=SERVER_URL=http://10.0.2.2:8080/ `
    "--dart-define=ASSISTANT_DEV_ACCESS_TOKEN=$token"
} finally {
  Pop-Location
}
