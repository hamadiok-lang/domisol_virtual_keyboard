# =====================================================================
# DOMISOL Virtual Keyboard v2.0 — Server Uji Lokal (Tanpa Python)
# Klik kanan -> Run with PowerShell, atau jalankan:
#   powershell -ExecutionPolicy Bypass -File .\preview-local.ps1
# =====================================================================
$ErrorActionPreference = "Stop"
$Root = if ($MyInvocation.MyCommand.Path) { Split-Path -Parent $MyInvocation.MyCommand.Path } else { (Get-Location).Path }
$Port = 8080
$Prefix = "http://localhost:$Port/"

$MimeMap = @{
    ".html" = "text/html; charset=utf-8"
    ".htm"  = "text/html; charset=utf-8"
    ".js"   = "application/javascript; charset=utf-8"
    ".mjs"  = "application/javascript; charset=utf-8"
    ".css"  = "text/css; charset=utf-8"
    ".json" = "application/json; charset=utf-8"
    ".png"  = "image/png"
    ".jpg"  = "image/jpeg"
    ".jpeg" = "image/jpeg"
    ".webp" = "image/webp"
    ".svg"  = "image/svg+xml"
    ".ico"  = "image/x-icon"
}

$Listener = New-Object System.Net.HttpListener
$Listener.Prefixes.Add($Prefix)

try {
    $Listener.Start()
} catch {
    $Port = 8088
    $Prefix = "http://localhost:$Port/"
    $Listener = New-Object System.Net.HttpListener
    $Listener.Prefixes.Add($Prefix)
    $Listener.Start()
}

Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host " DOMISOL Virtual Keyboard v2.0 — Local PWA Server" -ForegroundColor Cyan
Write-Host " URL   : $Prefix" -ForegroundColor Green
Write-Host " Folder: $Root" -ForegroundColor Gray
Write-Host " Tekan Ctrl+C untuk menghentikan server." -ForegroundColor Yellow
Write-Host "=====================================================" -ForegroundColor Cyan

Start-Process $Prefix | Out-Null

try {
    while ($Listener.IsListening) {
        $Context = $Listener.GetContext()
        $Request = $Context.Request
        $Response = $Context.Response

        $RelPath = [Uri]::UnescapeDataString($Request.Url.AbsolutePath.TrimStart("/"))
        if ([string]::IsNullOrWhiteSpace($RelPath)) { $RelPath = "index.html" }

        $SafePath = [System.IO.Path]::GetFullPath((Join-Path $Root ($RelPath -replace "/", "\")))
        $RootFull = [System.IO.Path]::GetFullPath($Root)

        if (-not $SafePath.StartsWith($RootFull, [System.StringComparison]::OrdinalIgnoreCase)) {
            $Response.StatusCode = 403
            $Response.Close()
            continue
        }

        if ((Test-Path $SafePath -PathType Leaf)) {
            $Ext = [System.IO.Path]::GetExtension($SafePath).ToLowerInvariant()
            if ($RelPath -ieq "manifest.json") {
                $Response.ContentType = "application/manifest+json; charset=utf-8"
            } elseif ($MimeMap.ContainsKey($Ext)) {
                $Response.ContentType = $MimeMap[$Ext]
            } else {
                $Response.ContentType = "application/octet-stream"
            }

            if ($RelPath -ieq "sw.js" -or $RelPath -ieq "version.json") {
                $Response.Headers.Add("Cache-Control", "no-store")
            }

            $Bytes = [System.IO.File]::ReadAllBytes($SafePath)
            $Response.ContentLength64 = $Bytes.Length
            $Response.OutputStream.Write($Bytes, 0, $Bytes.Length)
            $Response.StatusCode = 200
            Write-Host "200 /$RelPath" -ForegroundColor DarkGray
        } else {
            $Msg = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found: $RelPath")
            $Response.StatusCode = 404
            $Response.ContentType = "text/plain; charset=utf-8"
            $Response.ContentLength64 = $Msg.Length
            $Response.OutputStream.Write($Msg, 0, $Msg.Length)
            Write-Host "404 /$RelPath" -ForegroundColor Red
        }
        $Response.Close()
    }
} finally {
    $Listener.Stop()
    $Listener.Close()
}
