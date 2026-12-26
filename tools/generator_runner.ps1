<#
.SYNOPSIS
    Generate THIRD_PARTY_LICENSES.md for the whole SafeBoxApp.

.DESCRIPTION
    Runs the license generation pipeline once for all subprojects:
      1. generate_licenses.ps1 collects license texts from every
         subproject under SafeBoxApp into
         safebox/assets/files/third_party_licenses.json.
      2. generate_licenses_md.ps1 renders that JSON into
         SafeBoxApp/THIRD_PARTY_LICENSES.md.

    Each step is implemented by a sibling script in this tools/ directory.

.PARAMETER ProjectRoot
    Root directory containing the subprojects. Default: parent of this
    script directory (i.e. SafeBoxApp).

.PARAMETER MdOut
    Output Markdown file. Default: <ProjectRoot>/THIRD_PARTY_LICENSES.md.

.PARAMETER Subprojects
    Subproject folder names under ProjectRoot. Default: safebox, safebox_bridge.

.EXAMPLE
    .\tools\generator_runner.ps1
    Regenerate the license document for all subprojects.

.NOTES
    Requires PowerShell 5.1+.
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

function Step { param([string]$m) Write-Host ('==> {0}' -f $m) -ForegroundColor Cyan }
function Fail { param([string]$m) Write-Host ('ERROR: {0}' -f $m) -ForegroundColor Red; exit 1 }

if ([string]::IsNullOrWhiteSpace($MdOut)) {
    $MdOut = Join-Path $ProjectRoot 'THIRD_PARTY_LICENSES.md'
}
$MdOut = [System.IO.Path]::GetFullPath($MdOut)

$genJson = Join-Path $PSScriptRoot 'generate_licenses.ps1'
$genMd   = Join-Path $PSScriptRoot 'generate_licenses_md.ps1'
if (-not (Test-Path -LiteralPath $genJson)) { Fail ('Not found: {0}' -f $genJson) }
if (-not (Test-Path -LiteralPath $genMd))   { Fail ('Not found: {0}' -f $genMd) }

$jsonOut = Join-Path $ProjectRoot 'safebox\assets\files\third_party_licenses.json'

Step 'Collecting licenses from all subprojects'
$global:LASTEXITCODE = 0
& $genJson -ProjectRoot $ProjectRoot -Subprojects $Subprojects -OutFile $jsonOut
if ($LASTEXITCODE -ne 0) { Fail ('generate_licenses.ps1 failed (exit {0}).' -f $LASTEXITCODE) }
if (-not (Test-Path -LiteralPath $jsonOut)) { Fail ('Expected output missing: {0}' -f $jsonOut) }

Step ('Rendering {0}' -f $MdOut)
$mdDir = Split-Path -Parent $MdOut
if ($mdDir -and -not (Test-Path -LiteralPath $mdDir)) {
    New-Item -ItemType Directory -Force -Path $mdDir | Out-Null
}
$global:LASTEXITCODE = 0
& $genMd -InputJson $jsonOut -OutputMd $MdOut
if ($LASTEXITCODE -ne 0) { Fail ('generate_licenses_md.ps1 failed (exit {0}).' -f $LASTEXITCODE) }
if (-not (Test-Path -LiteralPath $MdOut)) { Fail ('Expected output missing: {0}' -f $MdOut) }

Write-Host ('Done. -> {0}' -f $MdOut) -ForegroundColor Green