<#
  build-ipcc.ps1 - packs Payload\TTDMobile_at.bundle into TTDMobile_at_1.0.0.ipcc

  Steps:
    1. Parses every .plist in the bundle (fails on broken XML).
    2. Warns about placeholder values still in carrier.plist.
    3. Zips the Payload folder into an .ipcc (an .ipcc is a plain ZIP).

  The result is UNSIGNED. iOS only applies carrier bundles signed by Apple,
  so this file is for review / submission, not for installing on a phone.

  Usage:  powershell -ExecutionPolicy Bypass -File .\build-ipcc.ps1
#>
$ErrorActionPreference = 'Stop'
$root    = $PSScriptRoot
$bundle  = Join-Path $root 'Payload\TTDMobile_at.bundle'
$version = '1.0.0'
$out     = Join-Path $root "TTDMobile_at_$version.ipcc"

# 1. Validate XML
$required = 'Info.plist', 'version.plist', 'carrier.plist'
foreach ($name in $required) {
    $file = Join-Path $bundle $name
    if (-not (Test-Path $file)) { throw "Missing $name in $bundle" }
    try {
        $settings = New-Object System.Xml.XmlReaderSettings
        $settings.DtdProcessing = 'Ignore'
        $reader = [System.Xml.XmlReader]::Create($file, $settings)
        while ($reader.Read()) { }
        $reader.Close()
        Write-Host "OK      $name"
    } catch {
        throw "Invalid XML in ${name}: $($_.Exception.Message)"
    }
}

# 2. Open TODOs
$placeholders = 'TODO', '\+43 1 0000000'
$todos = Select-String -Path (Join-Path $bundle 'carrier.plist') -Pattern $placeholders
if ($todos) {
    Write-Host ""
    Write-Warning "$($todos.Count) placeholder value(s) left in carrier.plist (see README, Open items):"
    $todos | ForEach-Object { Write-Host ("  line {0}: {1}" -f $_.LineNumber, $_.Line.Trim()) }
    Write-Host ""
}

# 3. Zip
if (Test-Path $out) { Remove-Item $out -Force }
$tmpZip = "$out.zip"
if (Test-Path $tmpZip) { Remove-Item $tmpZip -Force }
Compress-Archive -Path (Join-Path $root 'Payload') -DestinationPath $tmpZip
Move-Item $tmpZip $out
Write-Host "Built   $out"
