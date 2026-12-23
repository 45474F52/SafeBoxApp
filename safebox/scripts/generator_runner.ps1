#requires -Version 5.1

[CmdletBinding()]
param(
    [string]$ProjectRoot = (Get-Location).Path,
    [string]$MdOut       = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Step { param([string]$m) Write-Host "==> $m" -ForegroundColor Cyan }
function Fail { param([string]$m) Write-Host "ERROR: $m" -ForegroundColor Red; exit 1 }

$dart = Get-Command dart -ErrorAction SilentlyContinue
if (-not $dart) { Fail 'dart not found in PATH.' }

Push-Location $ProjectRoot
try {
    if (-not (Test-Path 'pubspec.yaml')) {
        Fail "pubspec.yaml not found in '$ProjectRoot'."
    }

    if ([string]::IsNullOrWhiteSpace($MdOut)) {
        $MdOut = Join-Path (Split-Path $ProjectRoot -Parent) 'THIRD_PARTY_LICENSES.md'
    }

    $scriptsDir = Join-Path $ProjectRoot 'scripts'
    if (-not (Test-Path $scriptsDir)) { $scriptsDir = $ProjectRoot }

    $jsonScript = Join-Path $scriptsDir 'generate_licenses_json.dart'
    $mdScript   = Join-Path $scriptsDir 'generate_third_party_licenses_md.dart'
    if (-not (Test-Path $jsonScript)) { Fail "Not found: $jsonScript" }
    if (-not (Test-Path $mdScript))   { Fail "Not found: $mdScript" }

    Step 'Generating third_party_licenses.json'
    & dart run $jsonScript
    if ($LASTEXITCODE -ne 0) { Fail "generate_licenses_json.dart failed (exit $LASTEXITCODE)." }

    $jsonOut = Join-Path $ProjectRoot 'assets/files/third_party_licenses.json'
    if (-not (Test-Path $jsonOut)) { Fail "Expected output missing: $jsonOut" }

    Step "Generating $MdOut"
    $mdDir = Split-Path $MdOut -Parent
    if ($mdDir -and -not (Test-Path $mdDir)) {
        New-Item -ItemType Directory -Path $mdDir -Force | Out-Null
    }
    & dart run $mdScript $jsonOut $MdOut
    if ($LASTEXITCODE -ne 0) { Fail "generate_third_party_licenses_md.dart failed (exit $LASTEXITCODE)." }

    if (-not (Test-Path $MdOut)) { Fail "Expected output missing: $MdOut" }

    Write-Host 'Done.' -ForegroundColor Green
}
finally {
    Pop-Location
}