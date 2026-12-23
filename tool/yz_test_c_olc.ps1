# Üçüncü gizli test setinin (yz-test-c) tek seferlik ölçümü; tek komut bütün
# işi yapar. Anahtarı yalnız bu pencere görür; ekrana ve diske yazılmaz.
# 1) Şifreli set yoksa C:\ilim-testc\yz-test-c.jsonl şifrelenir, doğrulanır
#    ve düz dosya silinir. 2) Sunucunun açık olduğu denetlenir. 3) Ölçülür.
# Rapor yalnız toplamları içerir. Gerçek süre sınırlarıyla ölçülür: sunucu
# betiği -GercekSure ile başlatılmalıdır.
# Kullanım: powershell -ExecutionPolicy Bypass -File C:\ilim_yolu\tool\yz_test_c_olc.ps1
# Yarıda kalırsa aynı komuta -Devam ekleyin.
param([switch] $Devam)
$ErrorActionPreference = 'Stop'
$tokenFile = 'C:\ilim-gizli\dev-token.txt'
$duz = 'C:\ilim-testc\yz-test-c.jsonl'
$sifreli = Join-Path $PSScriptRoot '..\content\yz-degerlendirme\yz-test-c.jsonl.enc'
$port = 8080
if (-not (Test-Path $tokenFile)) { throw 'Geliştirme belirteci dosyası yok.' }
$secure = Read-Host 'YZ test seti anahtarını yapıştır (ekranda görünmez)' -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try { $key = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr).Trim() }
finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
if ([string]::IsNullOrWhiteSpace($key)) { throw 'Anahtar boş.' }
$env:YZ_TEST_KEY = $key
$key = $null
$env:ASSISTANT_DEV_ACCESS_TOKEN = (Get-Content -Raw $tokenFile).Trim()
$rapor = '..\..\docs\arastirma\2026-12-22-b5-niyet-olcumu-c.md'
Push-Location (Join-Path $PSScriptRoot '..\packages\ilim_online_data')
try {
  if (-not (Test-Path -LiteralPath $sifreli)) {
    if (-not (Test-Path -LiteralPath $duz)) {
      throw "Test seti bulunamadı: ne şifreli dosya ($sifreli) ne de düz dosya ($duz) var. Önce set yazılmalı. Ölçüm başlatılmadı."
    }
    # Yeni şifreli dosya doğrulanamazsa (ya da işlem yarıda kesilirse) silinir;
    # düz dosya yalnız doğrulama geçtikten sonra silinir.
    $tamam = $false
    try {
      dart run tool/niyet_olcum.dart sifrele --in $duz --out $sifreli
      if ($LASTEXITCODE -ne 0) { throw 'Set şifrelenemedi (yukarıdaki iletiye bakın). Düz dosya yerinde duruyor. Ölçüm başlatılmadı.' }
      dart run tool/niyet_olcum.dart dogrula --set test-c
      if ($LASTEXITCODE -ne 0) { throw 'Yeni şifreli set doğrulanamadı; şifreli dosya silindi, düz dosya yerinde duruyor. Ölçüm başlatılmadı.' }
      $tamam = $true
    }
    finally {
      if (-not $tamam -and (Test-Path -LiteralPath $sifreli)) { Remove-Item -LiteralPath $sifreli -Force }
    }
    Remove-Item -LiteralPath $duz -Force
    Write-Host 'Set şifrelendi ve doğrulandı; düz dosya silindi. Anahtarı saklayın: -Devam için yine gerekir.'
  }
  else {
    dart run tool/niyet_olcum.dart dogrula --set test-c
    if ($LASTEXITCODE -ne 0) { throw 'Set doğrulanamadı (anahtar yanlış olabilir). Ölçüm başlatılmadı.' }
    if (Test-Path -LiteralPath $duz) { Write-Warning "Düz dosya hâlâ duruyor: $duz (şifreli set zaten vardı, bu dosyaya dokunulmadı)." }
  }
  # Sunucu açık değilse ölçüme hiç başlanmaz (kilit yakılmaz).
  $istemci = New-Object Net.Sockets.TcpClient
  try { $istemci.Connect('localhost', $port) }
  catch { throw "Sunucu çalışmıyor (port $port). Önce sunucu betiğini başlatın (ayrı bir pencerede tool\claude_gelistirme_sunucu.ps1 -GercekSure), sonra bu komutu yeniden çalıştırın. Ölçüm başlatılmadı." }
  finally { $istemci.Close() }
  $ek = @()
  if ($Devam) { $ek += '--devam' }
  dart run tool/niyet_olcum.dart olc --set test-c --provider server --url "http://localhost:$port/" --aralik-ms 3000 --rapor $rapor @ek
  if ($LASTEXITCODE -eq 3) { Write-Host 'Ölçüm yarım kaldı. Sorun giderilince aynı komuta -Devam ekleyerek sürdürün.' }
}
finally {
  Pop-Location
  Remove-Item Env:YZ_TEST_KEY -ErrorAction SilentlyContinue
  Remove-Item Env:ASSISTANT_DEV_ACCESS_TOKEN -ErrorAction SilentlyContinue
}
