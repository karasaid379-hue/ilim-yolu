# Claude tanısı: anahtarı gizli girişle alır, ortam değişkeniyle (yalnız bu
# süreçte) Dart aracına verir, bitince siler.
# Kullanım: powershell -ExecutionPolicy Bypass -File C:\ilim_yolu\tool\claude_tani.ps1
$ErrorActionPreference = 'Stop'
$secure = Read-Host 'Anthropic API anahtarını yapıştır (ekranda görünmez)' -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try { $key = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr).Trim() }
finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
if ([string]::IsNullOrWhiteSpace($key)) { throw 'Anahtar boş.' }
$env:CLAUDE_TANI_KEY = $key
$key = $null
Push-Location (Join-Path $PSScriptRoot '..\backend\ilim_server')
try { dart run tool/claude_tani.dart }
finally { Pop-Location; Remove-Item Env:CLAUDE_TANI_KEY -ErrorAction SilentlyContinue }
