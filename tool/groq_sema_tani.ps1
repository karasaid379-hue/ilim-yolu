# Groq şema tanısı sarmalayıcısı: anahtarı gizli girişle alır, ortam
# değişkeniyle (yalnız bu süreçte) Dart aracına verir, bitince siler.
# Kullanım: powershell -ExecutionPolicy Bypass -File C:\ilim_yolu\tool\groq_sema_tani.ps1
param([switch] $Icerik, [ValidateSet('schema','json-object','duz')] [string] $Bicim = 'schema')
$ErrorActionPreference = 'Stop'
$secure = Read-Host 'Groq API anahtarını yapıştır (ekranda görünmez)' -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try { $key = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr).Trim() }
finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
if ([string]::IsNullOrWhiteSpace($key)) { throw 'Anahtar boş.' }
$env:GROQ_TANI_KEY = $key
$key = $null
Push-Location (Join-Path $PSScriptRoot '..\backend\ilim_server')
try { if ($Icerik) { dart run tool/groq_sema_tani.dart --icerik "--$Bicim" } else { dart run tool/groq_sema_tani.dart } }
finally { Pop-Location; Remove-Item Env:GROQ_TANI_KEY -ErrorAction SilentlyContinue }
