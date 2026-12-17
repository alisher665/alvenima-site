<#
    Builds download\version.json next to download\alvenima.apk.

    Run from the alvenima-site folder:
        .\make-version-json.ps1 -VerCode 10 -VerName "1.9"

    The script computes the APK size and SHA-256 and writes version.json
    without BOM (Android JSONObject must parse it).
#>
param(
    [Parameter(Mandatory = $true)][int]$VerCode,
    [Parameter(Mandatory = $true)][string]$VerName,
    [string]$ApkPath = "",
    [string]$OutPath = "",
    [string]$Url = "https://alvenima.ru/download/alvenima.apk"
)

$ErrorActionPreference = "Stop"

$baseDir = $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($baseDir)) {
    $baseDir = (Get-Location).Path
}

if ([string]::IsNullOrWhiteSpace($ApkPath)) {
    $ApkPath = Join-Path $baseDir "download\alvenima.apk"
}
if ([string]::IsNullOrWhiteSpace($OutPath)) {
    $OutPath = Join-Path $baseDir "download\version.json"
}

if (-not (Test-Path -LiteralPath $ApkPath)) {
    throw "APK not found: $ApkPath"
}

$apk = Get-Item -LiteralPath $ApkPath
$hash = (Get-FileHash -LiteralPath $ApkPath -Algorithm SHA256).Hash.ToLowerInvariant()

$data = [ordered]@{
    verCode = $VerCode
    verName = $VerName
    url     = $Url
    size    = [int64]$apk.Length
    sha256  = $hash
}

$json = $data | ConvertTo-Json -Compress
$outDir = Split-Path -Parent $OutPath
if (-not (Test-Path -LiteralPath $outDir)) {
    New-Item -ItemType Directory -Path $outDir | Out-Null
}

$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
[System.IO.File]::WriteAllText($OutPath, $json, $utf8NoBom)

Write-Host "Done: $OutPath"
Write-Host $json
