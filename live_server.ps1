# ============================================================
#  SPX Replay - Serveur local (statique + relais cours Yahoo)
#  Lancer :  powershell -ExecutionPolicy Bypass -File live_server.ps1
#  Puis ouvrir :  http://localhost:8765/
# ============================================================
[System.Threading.Thread]::CurrentThread.CurrentCulture=[System.Globalization.CultureInfo]::InvariantCulture
$port = 8765
$root = $PSScriptRoot
$ua   = "Mozilla/5.0"

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
try { $listener.Start() } catch {
  Write-Host "Impossible de demarrer sur le port $port : $($_.Exception.Message)" -ForegroundColor Red
  exit 1
}
Write-Host "============================================" -ForegroundColor Green
Write-Host " SPX Replay LIVE en marche" -ForegroundColor Green
Write-Host " Ouvre :  http://localhost:$port/" -ForegroundColor Yellow
Write-Host " (Ctrl+C dans cette fenetre pour arreter)" -ForegroundColor Gray
Write-Host "============================================" -ForegroundColor Green

$ctypes = @{ ".html"="text/html; charset=utf-8"; ".js"="application/javascript; charset=utf-8"; ".css"="text/css"; ".json"="application/json"; ".csv"="text/csv" }

function Send-Json($res, $obj) {
  $json = $obj | ConvertTo-Json -Compress -Depth 6
  $buf  = [System.Text.Encoding]::UTF8.GetBytes($json)
  $res.ContentType = "application/json; charset=utf-8"
  $res.AddHeader("Access-Control-Allow-Origin","*")
  $res.OutputStream.Write($buf,0,$buf.Length)
}

function Get-Quote($sym) {
  $url = "https://query1.finance.yahoo.com/v8/finance/chart/$([uri]::EscapeDataString($sym))?interval=1m&range=1d"
  $j = Invoke-RestMethod -Uri $url -UserAgent $ua -TimeoutSec 8
  $m = $j.chart.result[0].meta
  return [ordered]@{
    symbol    = $sym
    price     = [double]$m.regularMarketPrice
    prevClose = [double]$m.chartPreviousClose
    time      = [long]$m.regularMarketTime
    currency  = $m.currency
    state     = $m.marketState   # PRE / REGULAR / POST / CLOSED
  }
}

function Get-Intraday($sym, $interval, $range) {
  if (-not $interval) { $interval = "1m" }
  if (-not $range) { $range = "1d" }
  $url = "https://query1.finance.yahoo.com/v8/finance/chart/$([uri]::EscapeDataString($sym))?interval=$interval&range=$range"
  $j = Invoke-RestMethod -Uri $url -UserAgent $ua -TimeoutSec 12
  $res = $j.chart.result[0]
  $bars = New-Object System.Collections.ArrayList
  if ($res.timestamp) {
    $ts=$res.timestamp; $q=$res.indicators.quote[0]
    for ($i=0;$i -lt $ts.Count;$i++){
      if ($null -ne $q.open[$i] -and $null -ne $q.close[$i]) {
        [void]$bars.Add([ordered]@{ t=[long]$ts[$i]; o=[math]::Round([double]$q.open[$i],2); h=[math]::Round([double]$q.high[$i],2); l=[math]::Round([double]$q.low[$i],2); c=[math]::Round([double]$q.close[$i],2) })
      }
    }
  }
  return @{ symbol=$sym; bars=$bars }
}

while ($listener.IsListening) {
  try {
    $ctx = $listener.GetContext()
    $req = $ctx.Request; $res = $ctx.Response
    $path = $req.Url.AbsolutePath
    if ($path -eq "/quote") {
      $sym = $req.QueryString["symbol"]; if(-not $sym){ $sym="ES=F" }
      try { Send-Json $res (Get-Quote $sym) } catch { Send-Json $res @{error=$_.Exception.Message} }
    }
    elseif ($path -eq "/intraday") {
      $sym = $req.QueryString["symbol"]; if(-not $sym){ $sym="ES=F" }
      $interval = $req.QueryString["interval"]
      $range = $req.QueryString["range"]
      try { Send-Json $res (Get-Intraday $sym $interval $range) } catch { Send-Json $res @{error=$_.Exception.Message} }
    }
    else {
      if ($path -eq "/" -or $path -eq "") { $path="/index.html" }
      $file = Join-Path $root ($path.TrimStart("/"))
      if (Test-Path $file -PathType Leaf) {
        $bytes = [System.IO.File]::ReadAllBytes($file)
        $ext = [System.IO.Path]::GetExtension($file).ToLower()
        if ($ctypes.ContainsKey($ext)) { $res.ContentType = $ctypes[$ext] }
        $res.OutputStream.Write($bytes,0,$bytes.Length)
      } else {
        $res.StatusCode = 404
        $b=[System.Text.Encoding]::UTF8.GetBytes("404"); $res.OutputStream.Write($b,0,$b.Length)
      }
    }
    $res.OutputStream.Close()
  } catch {
    # ignore client disconnects
  }
}
