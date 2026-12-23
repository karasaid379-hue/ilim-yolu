# Yapay zekâ avatarını (B6) SAHTE sağlayıcıyla denemek için geliştirme
# sunucusu. Gerçek modele istek gitmez, ücret oluşmaz.
#
# - Geliştirici belirteci depo dışındadır: C:\ilim-gizli\dev-token.txt
# - Onay imza anahtarı her açılışta rastgele üretilir, hiçbir yere yazılmaz.
#
# Kullanım: powershell -ExecutionPolicy Bypass -File C:\ilim_yolu\tool\avatar_deneme_sunucu.ps1
# Durdurmak için: Ctrl+C

$ErrorActionPreference = 'Stop'

function New-Secret {
  $bytes = New-Object byte[] 32
  [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
  ($bytes | ForEach-Object { $_.ToString('x2') }) -join ''
}

$tokenFile = 'C:\ilim-gizli\dev-token.txt'
if (-not (Test-Path $tokenFile)) {
  New-Item -ItemType Directory -Force -Path (Split-Path $tokenFile) | Out-Null
  New-Secret | Set-Content -NoNewline -Encoding ascii -Path $tokenFile
}

$pushed = $false
try {
  $env:ASSISTANT_ENABLED = 'true'
  $env:ASSISTANT_PROVIDER = 'fake'
  $env:AVATAR_ENABLED = 'true'
  $env:ASSISTANT_DEV_ACCESS_TOKEN = (Get-Content $tokenFile -Raw).Trim()
  $env:SERVERPOD_PASSWORD_avatarConsentSigningKey = New-Secret
  if (-not $env:SERVERPOD_PG_CACHE_DIR) { $env:SERVERPOD_PG_CACHE_DIR = 'C:\serverpod-pg' }
  if (-not $env:PUB_CACHE) { $env:PUB_CACHE = 'C:\pub-cache' }

  Push-Location (Join-Path $PSScriptRoot '..\backend\ilim_server')
  $pushed = $true
  Write-Host 'Sunucu başlıyor (sahte yapay zekâ, ücretsiz). Bu pencere açık kalsın. Durdurmak için Ctrl+C.'
  dart run bin/main.dart --apply-migrations
} finally {
  if ($pushed) { Pop-Location }
  Remove-Item Env:SERVERPOD_PASSWORD_avatarConsentSigningKey, Env:ASSISTANT_DEV_ACCESS_TOKEN,
    Env:ASSISTANT_ENABLED, Env:ASSISTANT_PROVIDER, Env:AVATAR_ENABLED -ErrorAction SilentlyContinue
}
