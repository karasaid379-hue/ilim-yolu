# Geliştirme sunucusunu Groq'taki ücretsiz Qwen modeliyle başlatır (B5
# ölçümü; Groq OpenAI uyumlu uç sunar). Yalnız geliştirme ve sentetik veri
# içindir: Groq üçüncü taraftır ve ücretsiz katmanın veri koşulları ayrıca
# denetlenmelidir (console.groq.com > Data Controls). Gerçek kullanıcı
# metni bu yoldan ASLA gitmez. Canlı sağlayıcı kararı ayrıdır (ADR 0025).
#
# - Groq API anahtarı ekranda görünmeden sorulur, dosyaya yazılmaz, yalnız
#   bu sunucu sürecinin ortamında (SERVERPOD_PASSWORD_selfhostedApiKey)
#   yaşar ve sunucu kapanınca silinir.
# - Geliştirici erişim belirteci depo dışında, C:\ilim-gizli\dev-token.txt.
# - Groq'ta düşünmeyi kapatma parametresi reasoning_effort'tur
#   (chat_template_kwargs 400 verir); bu yüzden SELFHOSTED_THINKING_STYLE.
# - Ücretsiz sınırlar (qwen/qwen3.8-27b): dakikada 10 istek, günde 100 istek,
#   dakikada 8K ve günde 200K token. Günlük sınır dolunca sunucu 429
#   "per day" görür ve çağrıları kapatır; ertesi gün yeniden başlatılır.
#
# Kullanım: powershell -ExecutionPolicy Bypass -File C:\ilim_yolu\tool\groq_gelistirme_sunucu.ps1
# Durdurmak için: Ctrl+C

param([string] $Model = 'qwen/qwen3.8-27b')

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

$secure = Read-Host 'Groq API anahtarını yapıştır (ekranda görünmez)' -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try { $key = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr).Trim() }
finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
if ([string]::IsNullOrWhiteSpace($key)) { throw 'Anahtar boş; sunucu başlatılmadı.' }
$env:SERVERPOD_PASSWORD_selfhostedApiKey = $key
$key = $null

$env:ASSISTANT_ENABLED = 'true'
$env:ASSISTANT_PROVIDER = 'selfhosted'
$env:SELFHOSTED_BASE_URL = 'https://api.groq.com/openai'
$env:SELFHOSTED_MODEL = $Model.Trim()
$env:SELFHOSTED_DISABLE_THINKING = 'true'
$env:SELFHOSTED_THINKING_STYLE = 'reasoning_effort'
# Groq'ta strict:true bizim sema ile 400 verir; cikti kapisi her durumda dogrular.
$env:SELFHOSTED_STRICT_SCHEMA = 'false'
# Groq'ta json_schema modu model anahtarlarini bozuyor (".intent"); json_object dogru calisiyor.
$env:SELFHOSTED_RESPONSE_FORMAT = 'json_object'
# Dakikalık kota (429) ve geçici hatada bekleyip en çok 3 kez yeniden dener.
$env:ASSISTANT_DEV_PROVIDER_TIMEOUT_MS = '30000'
$env:ASSISTANT_DEV_ACCESS_TOKEN = (Get-Content $tokenFile -Raw).Trim()
if (-not $env:SERVERPOD_PG_CACHE_DIR) { $env:SERVERPOD_PG_CACHE_DIR = 'C:\serverpod-pg' }

Push-Location (Join-Path $PSScriptRoot '..\backend\ilim_server')
try {
  Write-Host 'Sunucu başlıyor (geliştirme kipi, Groq üzerinden Qwen). Durdurmak için Ctrl+C.'
  dart run bin/main.dart --apply-migrations
} finally {
  Pop-Location
  Remove-Item Env:SERVERPOD_PASSWORD_selfhostedApiKey, Env:ASSISTANT_DEV_ACCESS_TOKEN,
    Env:ASSISTANT_PROVIDER, Env:SELFHOSTED_BASE_URL, Env:SELFHOSTED_MODEL,
    Env:SELFHOSTED_DISABLE_THINKING, Env:SELFHOSTED_THINKING_STYLE, Env:SELFHOSTED_STRICT_SCHEMA, Env:SELFHOSTED_RESPONSE_FORMAT,
    Env:ASSISTANT_DEV_PROVIDER_TIMEOUT_MS -ErrorAction SilentlyContinue
}
