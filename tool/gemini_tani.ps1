# Gemini API tanı betiği (B5). Sunucu ölçümü "sağlayıcı kesintisi" ile
# durduğunda neyin düştüğünü ayırmak için. Yalnız sabit test metinleri
# gönderir; kullanıcı metni ya da değerlendirme seti gönderilmez.
# Anahtar ekranda görünmeden sorulur, dosyaya yazılmaz, çıktıya basılmaz.
#
# Kullanım: powershell -ExecutionPolicy Bypass -File C:\ilim_yolu\tool\gemini_tani.ps1
#   -Model <ad>  : tek modeli adım adım dener (varsayılan gemini-4-hydrogen)
#   -Tara        : erişilebilen bütün gemini-4 metin modellerini aynı küçük
#                  JSON isteğiyle dener (canlı/çeviri modelleri hariç)

param([string]$Model = 'gemini-4-hydrogen', [switch]$Tara)

$ErrorActionPreference = 'Stop'
$model = $Model
$base = 'https://generativelanguage.googleapis.com/v1beta'

$secure = Read-Host 'Gemini API anahtarını yapıştır (ekranda görünmez)' -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try { $key = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr).Trim() }
finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }

function Invoke-Tani([string]$name, [string]$method, [string]$url, $bodyObj) {
  $sw = [Diagnostics.Stopwatch]::StartNew()
  try {
    $p = @{ Uri = $url; Method = $method; Headers = @{ 'x-goog-api-key' = $key };
            UseBasicParsing = $true; TimeoutSec = 30 }
    if ($bodyObj) {
      $p.Body = [Text.Encoding]::UTF8.GetBytes(($bodyObj | ConvertTo-Json -Depth 20 -Compress))
      $p.ContentType = 'application/json; charset=utf-8'
    }
    $r = Invoke-WebRequest @p
    '{0,-34} {1}  {2,6} ms' -f $name, [int]$r.StatusCode, $sw.ElapsedMilliseconds
  } catch {
    $resp = $_.Exception.Response
    $code = 'ag-hatasi'; $msg = $_.Exception.Message
    if ($resp) {
      $code = [int]$resp.StatusCode
      $txt = (New-Object IO.StreamReader($resp.GetResponseStream())).ReadToEnd()
      try { $msg = (ConvertFrom-Json $txt).error.message } catch { $msg = $txt }
    }
    if ($msg.Length -gt 300) { $msg = $msg.Substring(0, 300) }
    '{0,-34} {1}  {2,6} ms  {3}' -f $name, $code, $sw.ElapsedMilliseconds, $msg
  }
  Start-Sleep -Seconds 5
}

$contents = @(@{ role = 'user'; parts = @(@{ text = 'Merhaba de.' }) })
$schema = @{ type = 'object'; properties = @{ cevap = @{ type = 'string' } }; required = @('cevap') }

if ($Tara) {
  Write-Host 'Tarama: her model için JSON şemalı küçük istek (aralarda 5 sn).'
  $list = Invoke-RestMethod -Uri "$base/models?pageSize=200" -Headers @{ 'x-goog-api-key' = $key } -UseBasicParsing
  $names = $list.models | Where-Object { $_.name -like 'models/gemini-4*' -and $_.name -notlike '*live*' } |
    ForEach-Object { $_.name.Substring(7) }
  foreach ($m in $names) {
    Invoke-Tani $m 'POST' "$base/models/${m}:generateContent" @{ contents = $contents;
      generationConfig = @{ responseMimeType = 'application/json'; responseJsonSchema = $schema;
        maxOutputTokens = 1024 } }
  }
  $key = $null
  return
}

Write-Host "Model: $model  (her deneme arasında 5 sn beklenir)"
Invoke-Tani '1 model bilgisi' 'GET' "$base/models/$model" $null
$url = "$base/models/${model}:generateContent"
Invoke-Tani '2 düz istek' 'POST' $url @{ contents = $contents }
Invoke-Tani '3 + sistem + JSON şeması' 'POST' $url @{ contents = $contents;
  systemInstruction = @{ parts = @(@{ text = 'Yalnız JSON döndür.' }) };
  generationConfig = @{ responseMimeType = 'application/json'; responseJsonSchema = $schema } }
Invoke-Tani '4 + düşünme LOW' 'POST' $url @{ contents = $contents;
  generationConfig = @{ responseMimeType = 'application/json'; responseJsonSchema = $schema;
    thinkingConfig = @{ thinkingLevel = 'LOW' } } }
Invoke-Tani '5 + maxOutputTokens 1024' 'POST' $url @{ contents = $contents;
  generationConfig = @{ responseMimeType = 'application/json'; responseJsonSchema = $schema;
    thinkingConfig = @{ thinkingLevel = 'LOW' }; maxOutputTokens = 1024 } }
Invoke-Tani '6 + store:false (sunucunun isteği)' 'POST' $url @{ contents = $contents; store = $false;
  generationConfig = @{ responseMimeType = 'application/json'; responseJsonSchema = $schema;
    thinkingConfig = @{ thinkingLevel = 'LOW' }; maxOutputTokens = 1024 } }

Write-Host ''
Write-Host 'Erişilebilen Gemini modelleri (adı "gemini-4" içerenler):'
try {
  $list = Invoke-RestMethod -Uri "$base/models?pageSize=200" -Headers @{ 'x-goog-api-key' = $key } -UseBasicParsing
  $list.models | Where-Object { $_.name -like '*gemini-4*' } | ForEach-Object { '  ' + $_.name }
} catch { '  liste alınamadı: ' + $_.Exception.Message }
$key = $null
