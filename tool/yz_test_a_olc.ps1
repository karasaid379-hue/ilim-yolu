# Gizli test setinin (yz-test-a) tek seferlik ölçümü. Anahtarı yalnız bu
# pencere görür; ekrana ve diske yazılmaz. Önce anahtar `dogrula` ile denenir,
# geçerse ölçüm başlar. Rapor yalnız toplamları içerir.
# Kullanım: powershell -ExecutionPolicy Bypass -File C:\ilim_yolu\tool\yz_test_a_olc.ps1
# Yarıda kalırsa aynı komuta -Devam ekleyin.
param([switch] $Devam)
$ErrorActionPreference = 'Stop'
$tokenFile = 'C:\ilim-gizli\dev-token.txt'
if (-not (Test-Path $tokenFile)) { throw 'Geliştirme belirteci dosyası yok.' }
$secure = Read-Host 'YZ test seti anahtarını yapıştır (ekranda görünmez)' -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try { $key = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr).Trim() }
finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
if ([string]::IsNullOrWhiteSpace($key)) { throw 'Anahtar boş.' }
$env:YZ_TEST_KEY = $key
$key = $null
$env:ASSISTANT_DEV_ACCESS_TOKEN = (Get-Content -Raw $tokenFile).Trim()
$rapor = '..\..\docs\arastirma\2026-12-22-b5-niyet-olcumu.md'
Push-Location (Join-Path $PSScriptRoot '..\packages\ilim_online_data')
try {
  dart run tool/niyet_olcum.dart dogrula --set test-a
  if ($LASTEXITCODE -ne 0) { throw 'Set doğrulanamadı (anahtar yanlış olabilir). Ölçüm başlatılmadı.' }
  $ek = @()
  if ($Devam) { $ek += '--devam' }
  dart run tool/niyet_olcum.dart olc --set test-a --provider server --url http://localhost:8080/ --aralik-ms 3000 --sure-ms 120000 --rapor $rapor @ek
}
finally {
  Pop-Location
  Remove-Item Env:YZ_TEST_KEY -ErrorAction SilentlyContinue
  Remove-Item Env:ASSISTANT_DEV_ACCESS_TOKEN -ErrorAction SilentlyContinue
}
