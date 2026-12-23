# Geliştirme sunucusunu kendi kiraladığımız GPU'daki açık modelle başlatır
# (B5; ADR 0025: Qwen 3.8 27B, vLLM ya da llama.cpp llama-server, OpenAI
# uyumlu /v1/chat/completions). Yalnız geliştirme ve sentetik veri içindir;
# gerçek kullanıcı trafiği yok. Bu bilgisayarda model çalışmaz.
#
# - Model sunucusunun kök adresi parametredir (/v1 OLMADAN), örnek:
#     -BaseUrl https://gpu-ornek.example
#   Geliştirmede http yalnız localhost ve 127.0.0.1 için kabul edilir (ör. SSH
#   tüneli: -BaseUrl http://127.0.0.1:8000); uzak adres https olmalıdır.
# - Model sunucusu --api-key ile korunuyorsa anahtar ekranda görünmeden
#   sorulur (boş bırakılabilir). Anahtar dosyaya yazılmaz, yalnız bu sunucu
#   sürecinin ortamında (SERVERPOD_PASSWORD_selfhostedApiKey) yaşar ve sunucu
#   kapanınca silinir. passwords.yaml'a dokunulmaz.
# - Geliştirici erişim belirteci depo dışında, C:\ilim-gizli\dev-token.txt
#   dosyasında tutulur; yoksa güvenli rastgele kaynakla üretilir.
#
# Kullanım (PowerShell):
#   C:\ilim_yolu\tool\qwen_gelistirme_sunucu.ps1 -BaseUrl https://gpu-ornek.example
#   C:\ilim_yolu\tool\qwen_gelistirme_sunucu.ps1 -BaseUrl http://127.0.0.1:8000 -Model qwen3.8-27b-awq
#   Düşünme kapatma parametresi model sunucusunda sorun çıkarırsa: -DusunmeAcik
# Durdurmak için: Ctrl+C

param(
  [Parameter(Mandatory = $true)]
  [string] $BaseUrl,
  [string] $Model = '',
  [switch] $DusunmeAcik
)

$ErrorActionPreference = 'Stop'

$uri = $null
if (-not [Uri]::TryCreate($BaseUrl.Trim(), [UriKind]::Absolute, [ref] $uri)) {
  throw 'BaseUrl geçerli bir mutlak adres değil; sunucu başlatılmadı.'
}
$yerel = @('localhost', '127.0.0.1') -contains $uri.Host.ToLowerInvariant()
if ($uri.Scheme -ne 'https' -and -not ($uri.Scheme -eq 'http' -and $yerel)) {
  throw 'BaseUrl https olmalı (http yalnız localhost ve 127.0.0.1 için); sunucu başlatılmadı.'
}

$tokenFile = 'C:\ilim-gizli\dev-token.txt'
if (-not (Test-Path $tokenFile)) {
  New-Item -ItemType Directory -Force -Path (Split-Path $tokenFile) | Out-Null
  $bytes = New-Object byte[] 32
  [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
  (($bytes | ForEach-Object { $_.ToString('x2') }) -join '') |
    Set-Content -NoNewline -Encoding ascii -Path $tokenFile
  Write-Host "Yeni geliştirici belirteci üretildi: $tokenFile"
}

$secure = Read-Host 'Model sunucusu API anahtarı (ekranda görünmez; yoksa Enter)' -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try {
  $key = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
} finally {
  [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
}
if (-not [string]::IsNullOrWhiteSpace($key)) {
  $env:SERVERPOD_PASSWORD_selfhostedApiKey = $key.Trim()
}
$key = $null

$env:ASSISTANT_ENABLED = 'true'
$env:ASSISTANT_PROVIDER = 'selfhosted'
$env:SELFHOSTED_BASE_URL = $BaseUrl.Trim()
if (-not [string]::IsNullOrWhiteSpace($Model)) { $env:SELFHOSTED_MODEL = $Model.Trim() }
$env:SELFHOSTED_DISABLE_THINKING = if ($DusunmeAcik) { 'false' } else { 'true' }
$env:ASSISTANT_DEV_ACCESS_TOKEN = (Get-Content $tokenFile -Raw).Trim()
if (-not $env:SERVERPOD_PG_CACHE_DIR) { $env:SERVERPOD_PG_CACHE_DIR = 'C:\serverpod-pg' }

Push-Location (Join-Path $PSScriptRoot '..\backend\ilim_server')
try {
  Write-Host 'Sunucu başlıyor (geliştirme kipi, kendi sunucumuzdaki açık model). Durdurmak için Ctrl+C.'
  dart run bin/main.dart --apply-migrations
} finally {
  Pop-Location
  Remove-Item Env:SERVERPOD_PASSWORD_selfhostedApiKey, Env:ASSISTANT_DEV_ACCESS_TOKEN,
    Env:ASSISTANT_PROVIDER, Env:SELFHOSTED_BASE_URL, Env:SELFHOSTED_MODEL,
    Env:SELFHOSTED_DISABLE_THINKING -ErrorAction SilentlyContinue
}
