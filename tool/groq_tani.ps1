# Groq tanı betiği (B5, Qwen ölçümü). Yalnız sabit test metinleri gönderir;
# kullanıcı metni ya da değerlendirme seti gönderilmez.
# Anahtar ekranda görünmeden sorulur, dosyaya yazılmaz, çıktıya basılmaz.
#
# Kullanım: powershell -ExecutionPolicy Bypass -File C:\ilim_yolu\tool\groq_tani.ps1
#   (ilk çalıştırma) hesabındaki qwen modellerini listeler
#   -Model <ad> : o modeli adım adım dener (düz istek, JSON şemalı istek,
#                 düşünmeyi kapatma parametreleri) ve hız sınırı başlıklarını basar

param([string]$Model = '')

$ErrorActionPreference = 'Stop'
$base = 'https://api.groq.com/openai/v1'

$secure = Read-Host 'Groq API anahtarını yapıştır (ekranda görünmez)' -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try { $key = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr).Trim() }
finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
$headers = @{ Authorization = "Bearer $key" }

if (-not $Model) {
  $list = Invoke-RestMethod -Uri "$base/models" -Headers $headers -UseBasicParsing
  Write-Host 'Hesabında görünen qwen modelleri:'
  $list.data | Where-Object { $_.id -match 'qwen' } | ForEach-Object {
    '{0,-40} bağlam={1}' -f $_.id, $_.context_window
  }
  $key = $null
  return
}

function Invoke-Tani([string]$name, $bodyObj) {
  $sw = [Diagnostics.Stopwatch]::StartNew()
  try {
    $json = $bodyObj | ConvertTo-Json -Depth 20 -Compress
    $r = Invoke-WebRequest -Uri "$base/chat/completions" -Method POST -Headers $headers `
      -Body ([Text.Encoding]::UTF8.GetBytes($json)) -ContentType 'application/json; charset=utf-8' `
      -UseBasicParsing -TimeoutSec 60
    $usage = (ConvertFrom-Json $r.Content).usage
    '{0,-34} {1}  {2,6} ms  giris={3} cikis={4}' -f $name, [int]$r.StatusCode, $sw.ElapsedMilliseconds, $usage.prompt_tokens, $usage.completion_tokens
    foreach ($h in 'x-ratelimit-limit-requests','x-ratelimit-remaining-requests',
                   'x-ratelimit-limit-tokens','x-ratelimit-remaining-tokens') {
      if ($r.Headers[$h]) { '    {0} = {1}' -f $h, $r.Headers[$h] }
    }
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
  Start-Sleep -Seconds 4
}

$messages = @(@{ role = 'user'; content = 'Merhaba de.' })
$schema = @{ type = 'object'; properties = @{ cevap = @{ type = 'string' } };
             required = @('cevap'); additionalProperties = $false }
$rf = @{ type = 'json_schema'; json_schema = @{ name = 'cevap'; strict = $true; schema = $schema } }

Invoke-Tani '1 düz istek' @{ model = $Model; messages = $messages; max_tokens = 64 }
Invoke-Tani '2 + json_schema strict' @{ model = $Model; messages = $messages; max_tokens = 256; response_format = $rf }
Invoke-Tani '3 + temperature 0' @{ model = $Model; messages = $messages; max_tokens = 256; temperature = 0; response_format = $rf }
Invoke-Tani '4 + chat_template_kwargs' @{ model = $Model; messages = $messages; max_tokens = 256; temperature = 0; response_format = $rf; chat_template_kwargs = @{ enable_thinking = $false } }
Invoke-Tani '5 + reasoning_effort none' @{ model = $Model; messages = $messages; max_tokens = 256; temperature = 0; response_format = $rf; reasoning_effort = 'none' }
$key = $null
'Bitti.'
