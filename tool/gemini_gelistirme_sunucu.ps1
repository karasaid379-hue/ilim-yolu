# Geliştirme sunucusunu Gemini ücretsiz katmanıyla başlatır (B5; ADR 0022).
# Yalnız geliştirme ve sentetik veri içindir; gerçek kullanıcı trafiği yok.
#
# - Gemini anahtarı ekranda görünmeden sorulur; dosyaya yazılmaz, yalnız bu
#   sunucu sürecinin ortamında (SERVERPOD_PASSWORD_geminiApiKey) yaşar ve
#   sunucu kapanınca silinir. passwords.yaml'a dokunulmaz.
# - Geliştirici erişim belirteci depo dışında, C:\ilim-gizli\dev-token.txt
#   dosyasında tutulur; yoksa güvenli rastgele kaynakla üretilir.
#
# Kullanım (PowerShell):  C:\ilim_yolu\tool\gemini_gelistirme_sunucu.ps1
# Durdurmak için: Ctrl+C

$ErrorActionPreference = 'Stop'

$tokenFile = 'C:\ilim-gizli\dev-token.txt'
if (-not (Test-Path $tokenFile)) {
  New-Item -ItemType Directory -Force -Path (Split-Path $tokenFile) | Out-Null
  $bytes = New-Object byte[] 32
  [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
  (($bytes | ForEach-Object { $_.ToString('x2') }) -join '') |
    Set-Content -NoNewline -Encoding ascii -Path $tokenFile
  Write-Host "Yeni geliştirici belirteci üretildi: $tokenFile"
}

$secure = Read-Host 'Gemini API anahtarını yapıştır (ekranda görünmez)' -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try {
  $key = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
} finally {
  [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
}
if ([string]::IsNullOrWhiteSpace($key)) { throw 'Anahtar boş; sunucu başlatılmadı.' }

$env:SERVERPOD_PASSWORD_geminiApiKey = $key.Trim()
$key = $null
$env:ASSISTANT_ENABLED = 'true'
$env:ASSISTANT_PROVIDER = 'gemini'
$env:GEMINI_TIER = 'free'
$env:B5_FREE_DAILY_REQUEST_LIMIT = '2000'
$env:B5_FREE_DAILY_TOKEN_LIMIT = '20000000'
# Ucretsiz Hydrogen yavas (~17 sn): yalniz dogruluk olcumu icin uzun bekleme ve gecici hatada en cok 3 yeniden deneme.
$env:ASSISTANT_DEV_PROVIDER_TIMEOUT_MS = '25000'
$env:ASSISTANT_DEV_ACCESS_TOKEN = (Get-Content $tokenFile -Raw).Trim()
if (-not $env:SERVERPOD_PG_CACHE_DIR) { $env:SERVERPOD_PG_CACHE_DIR = 'C:\serverpod-pg' }

Push-Location (Join-Path $PSScriptRoot '..\backend\ilim_server')
try {
  Write-Host 'Sunucu başlıyor (geliştirme kipi, Gemini ücretsiz katman). Durdurmak için Ctrl+C.'
  dart run bin/main.dart --apply-migrations
} finally {
  Pop-Location
  Remove-Item Env:SERVERPOD_PASSWORD_geminiApiKey, Env:ASSISTANT_DEV_ACCESS_TOKEN,
    Env:ASSISTANT_PROVIDER, Env:GEMINI_TIER -ErrorAction SilentlyContinue
}
