<#
.SYNOPSIS
    Generate THIRD_PARTY_LICENSES.md for safebox and safebox_bridge.

.DESCRIPTION
    Orchestrates the license generation pipeline for every Dart/Flutter
    subproject under SafeBoxApp:
      1. For each subproject, runs generate_licenses.ps1 to produce a JSON
         file with collected license texts.
      2. Runs generate_licenses_md.ps1 to render a Markdown section.
      3. Concatenates the sections into a single SafeBoxApp/THIRD_PARTY_LICENSES.md.

    JSON output location:
      - For Flutter subprojects that have an assets/ directory (e.g. safebox),
        the JSON is written to <subproject>/assets/files/third_party_licenses.json
        so it can be bundled with the app.
      - For plain Dart subprojects without assets (e.g. safebox_bridge), the
        JSON is written to a temporary file and removed after rendering.

.PARAMETER ProjectRoot
    Root directory containing the subprojects. Default: parent of this
    script directory (i.e. SafeBoxApp).

.PARAMETER MdOut
    Output Markdown file. Default: <ProjectRoot>/THIRD_PARTY_LICENSES.md.

.PARAMETER Subprojects
    Subproject folder names under ProjectRoot. Default: safebox, safebox_bridge.

.EXAMPLE
    .\tools\generator_runner.ps1
    Regenerate the license document for both subprojects.

.NOTES
    Requires PowerShell 5.1+ and dart in PATH.
    Exit code 0 on success; 1 on error.
#>
[CmdletBinding()]
param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [string]$MdOut       = '',
    [string[]]$Subprojects = @('safebox', 'safebox_bridge')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Step { param([string]$m) Write-Host "==> $m" -ForegroundColor Cyan }
function Fail { param([string]$m) Write-Host "ERROR: $m" -ForegroundColor Red; exit 1 }

$dart = Get-Command dart -ErrorAction SilentlyContinue
if (-not $dart) { Fail 'dart not found in PATH.' }

if ([string]::IsNullOrWhiteSpace($MdOut)) {
    $MdOut = Join-Path $ProjectRoot 'THIRD_PARTY_LICENSES.md'
}

$genJson = Join-Path $PSScriptRoot 'generate_licenses.ps1'
$genMd   = Join-Path $PSScriptRoot 'generate_licenses_md.ps1'
if (-not (Test-Path $genJson)) { Fail "Not found: $genJson" }
if (-not (Test-Path $genMd))   { Fail "Not found: $genMd" }

$mdDir = Split-Path -Parent $MdOut
if ($mdDir -and -not (Test-Path $mdDir)) {
    New-Item -ItemType Directory -Force -Path $mdDir | Out-Null
}

$sections = [System.Collections.Generic.List[string]]::new()

foreach ($sub in $Subprojects) {
    $subDir = Join-Path $ProjectRoot $sub
    if (-not (Test-Path $subDir)) {
        Write-Warning "Subproject not found: $subDir (skipped)"
        continue
    }
    if (-not (Test-Path (Join-Path $subDir 'pubspec.yaml'))) {
        Write-Warning "pubspec.yaml not found in $subDir (skipped)"
        continue
    }

    Step "Processing $sub"

    Push-Location $subDir
    try {
        # Flutter subprojects (with assets/ directory) get the JSON inside the
        # project so it can be bundled. Plain Dart subprojects use a temp file.
        $hasAssets = Test-Path (Join-Path $subDir 'assets')
        if ($hasAssets) {
            $jsonOut = Join-Path $subDir 'assets/files/third_party_licenses.json'
            $removeJsonAfter = $false
        } else {
            $jsonOut = Join-Path ([System.IO.Path]::GetTempPath()) "third_party_licenses.$sub.json"
            $removeJsonAfter = $true
        }

        Step "  Generating JSON for $sub -> $jsonOut"
        & $genJson -OutFile $jsonOut
        if ($LASTEXITCODE -ne 0) { Fail "generate_licenses.ps1 failed for $sub (exit $LASTEXITCODE)." }
        if (-not (Test-Path $jsonOut)) { Fail "Expected output missing: $jsonOut" }

        $tmpMd = Join-Path ([System.IO.Path]::GetTempPath()) "THIRD_PARTY_LICENSES.$sub.md"
        Step "  Rendering Markdown for $sub"
        & $genMd -InputJson $jsonOut -OutputMd $tmpMd -Section $sub
        if ($LASTEXITCODE -ne 0) { Fail "generate_licenses_md.ps1 failed for $sub (exit $LASTEXITCODE)." }
        if (-not (Test-Path $tmpMd)) { Fail "Expected output missing: $tmpMd" }

        $sections.Add((Get-Content -Raw $tmpMd))
        Remove-Item $tmpMd -Force
        if ($removeJsonAfter -and (Test-Path $jsonOut)) {
            Remove-Item $jsonOut -Force
        }
    }
    finally {
        Pop-Location
    }
}

if ($sections.Count -eq 0) {
    Fail "No subprojects processed; nothing to write to $MdOut."
}

Set-Content -Path $MdOut -Value ($sections -join "`n`n") -Encoding UTF8
Write-Host "Done. -> $MdOut" -ForegroundColor Green