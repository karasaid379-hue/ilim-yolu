# Geliştirme sunucusunu Anthropic Claude Haiku 5.5 ile başlatır (B5 ölçümü;
# ADR 0026). Yalnız geliştirme ve sentetik veri içindir: gerçek kullanıcı
# metni bu yoldan ASLA gitmez. Uzak kiplerde sunucu bu sağlayıcıyla başlamaz
# (kAnthropicProductionCleared = false).
#
# - ÜCRETLİDİR: her çağrı Anthropic hesabından düşer. Günlük geliştirme
#   harcama tavanı 1 USD'dir (B5_DEV_SPEND_LIMIT_USD); dolunca sunucu
#   budgetExhausted döner, UTC gün başında sıfırlanır.
# - Anthropic API anahtarı ekranda görünmeden sorulur, dosyaya yazılmaz,
#   yalnız bu sunucu sürecinin ortamında (SERVERPOD_PASSWORD_anthropicApiKey)
#   yaşar ve sunucu kapanınca silinir.
# - Geliştirici erişim belirteci depo dışında, C:\ilim-gizli\dev-token.txt.
# - Model sabittir (claude-haiku-5-5). -DisableThinking düşünmeyi kapatır
#   (ANTHROPIC_DISABLE_THINKING); ölçüm boyunca değiştirilmez.
# - -GercekSure geliştirme süre gevşetmesini kapatır: sunucu canlıdaki 2,5/3,5
#   sn sınırıyla çalışır (süre hedefi ölçümü).
#
# Kullanım: powershell -ExecutionPolicy Bypass -File C:\ilim_yolu\tool\claude_gelistirme_sunucu.ps1
# Durdurmak için: Ctrl+C

param([switch] $DisableThinking, [switch] $GercekSure)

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

$secure = Read-Host 'Anthropic API anahtarını yapıştır (ekranda görünmez)' -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try { $key = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr).Trim() }
finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
if ([string]::IsNullOrWhiteSpace($key)) { throw 'Anahtar boş; sunucu başlatılmadı.' }

$pushed = $false
try {
  $env:SERVERPOD_PASSWORD_anthropicApiKey = $key
  $key = $null

  $env:ASSISTANT_ENABLED = 'true'
  $env:ASSISTANT_PROVIDER = 'anthropic'
  $env:ANTHROPIC_DISABLE_THINKING = if ($DisableThinking) { 'true' } else { 'false' }
  $env:B5_DEV_SPEND_LIMIT_USD = '1'
  # Dakikalık kota (429) ve geçici hatada bekleyip en çok 3 kez yeniden dener.
  if ($GercekSure) {
    Remove-Item Env:ASSISTANT_DEV_PROVIDER_TIMEOUT_MS -ErrorAction SilentlyContinue
  } else {
    $env:ASSISTANT_DEV_PROVIDER_TIMEOUT_MS = '30000'
  }
  $env:ASSISTANT_DEV_ACCESS_TOKEN = (Get-Content $tokenFile -Raw).Trim()
  if (-not $env:SERVERPOD_PG_CACHE_DIR) { $env:SERVERPOD_PG_CACHE_DIR = 'C:\serverpod-pg' }

  Push-Location (Join-Path $PSScriptRoot '..\backend\ilim_server')
  $pushed = $true
  Write-Host 'Sunucu başlıyor (geliştirme kipi, Claude Haiku 5.5, günlük tavan 1 USD). Durdurmak için Ctrl+C.'
  dart run bin/main.dart --apply-migrations
} finally {
  if ($pushed) { Pop-Location }
  Remove-Item Env:SERVERPOD_PASSWORD_anthropicApiKey, Env:ASSISTANT_DEV_ACCESS_TOKEN,
    Env:ASSISTANT_ENABLED, Env:ASSISTANT_PROVIDER, Env:ANTHROPIC_DISABLE_THINKING,
    Env:B5_DEV_SPEND_LIMIT_USD, Env:ASSISTANT_DEV_PROVIDER_TIMEOUT_MS -ErrorAction SilentlyContinue
}
