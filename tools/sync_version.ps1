<#
.SYNOPSIS
    Synchronize a single project version from VERSION file.

.DESCRIPTION
    Reads the version from VERSION file in the project root and writes it
    into every subproject:
      - safebox/pubspec.yaml            -> version: field
      - safebox_bridge/pubspec.yaml     -> version: field
      - browser_extension/manifest.json -> "version" field

    The version in VERSION file must match:
      major.minor.patch[+build | -prerelease]
    e.g. 1.0.0, 1.2.3+45, 2.0.0-beta.1

    The script is idempotent: if a file already contains the same version,
    it is not rewritten. Missing files are skipped with a warning and are
    not treated as an error.

.PARAMETER Help
    Show this help and exit. Alias: -h.

.EXAMPLE
    .\tools\sync_version.ps1
    Sync the version across all subprojects.

.EXAMPLE
    .\tools\sync_version.ps1 -Help
    Show this help.

.NOTES
    Exit codes:
      0  Success.
      1  VERSION file is missing or contains an invalid version.
#>
#Requires -Version 5.1
[CmdletBinding()]
param(
    [Alias('h')]
    [switch]$Help
)

if ($Help) {
    Get-Help $PSCommandPath -Full
    exit 0
}

$ErrorActionPreference = 'Stop'

$root        = Split-Path -Parent $PSScriptRoot
$versionFile = Join-Path $root 'VERSION'

if (-not (Test-Path $versionFile)) {
    Write-Error ('Not found: {0}' -f $versionFile)
    exit 1
}

$version = (Get-Content -Raw $versionFile).Trim()

if ($version -notmatch '^\d+\.\d+\.\d+([+-].+)?$') {
    Write-Error ('Invalid version in VERSION file: ''{0}''' -f $version)
    exit 1
}

Write-Host ('Syncing version: {0}' -f $version)

function Update-Pubspec([string]$file) {
    if (-not (Test-Path $file)) {
        Write-Host ('  Skipped (not found): {0}' -f $file)
        return
    }
    $before = Get-Content -Raw $file
    $pattern = '(?m)^version:\s*\S+'
    if ($before -match $pattern) {
        $after = [regex]::Replace($before, $pattern, ('version: {0}' -f $version))
    } else {
        $after = $before.TrimEnd() + "`n" + ('version: {0}' -f $version) + "`n"
    }
    if ($before -eq $after) {
        Write-Host ('  = {0} (unchanged)' -f $file)
    } else {
        Set-Content -Path $file -Value $after -NoNewline -Encoding utf8
        Write-Host ('  + {0}' -f $file)
    }
}

function Update-Manifest([string]$file) {
    if (-not (Test-Path $file)) {
        Write-Host ('  Skipped (not found): {0}' -f $file)
        return
    }
    $before = Get-Content -Raw $file
    $pattern = '"version"\s*:\s*"[^"]*"'
    $replacement = '"{0}": "{1}"' -f 'version', $version
    if ($before -match $pattern) {
        $after = [regex]::Replace($before, $pattern, $replacement)
    } else {
        $insert = "{{`n  `"version`": `"$version`","
        $after = [regex]::Replace($before, '\{', $insert, 1)
    }
    if ($before -eq $after) {
        Write-Host ('  = {0} (unchanged)' -f $file)
    } else {
        Set-Content -Path $file -Value $after -NoNewline -Encoding utf8
        Write-Host ('  + {0}' -f $file)
    }
}

Update-Pubspec  (Join-Path $root 'safebox/pubspec.yaml')
Update-Pubspec  (Join-Path $root 'safebox_bridge/pubspec.yaml')
Update-Manifest (Join-Path $root 'browser_extension/manifest.json')

Write-Host 'Done.'