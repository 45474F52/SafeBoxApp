<#
.SYNOPSIS
    Collect third-party license texts for a Dart/Flutter project into JSON.

.DESCRIPTION
    Reads .dart_tool/package_config.json, walks every resolved package, finds
    LICENSE / COPYING / UNLICENSE files in the package root, concatenates
    their contents and writes a JSON array of objects:
      { "package": "<name>", "license": "<text>" }

    Flutter SDK packages (paths containing /flutter/packages/ or
    /bin/cache/pkg/, and sky_engine) are skipped because Flutter registers
    their licenses itself.

    Must be run from the project root (the directory containing pubspec.yaml
    and .dart_tool/package_config.json).

.PARAMETER OutFile
    Output JSON path. Default: assets/files/third_party_licenses.json.

.EXAMPLE
    cd ..\safebox
    ..\tools\generate_licenses.ps1

.NOTES
    Requires PowerShell 5.1+.
    Exit code 0 on success; 1 on error (missing package_config.json, etc.).
#>
param(
    [string]$OutFile = 'assets/files/third_party_licenses.json'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$configFile = '.dart_tool/package_config.json'
if (-not (Test-Path $configFile)) {
    Write-Error "package_config.json not found. Run 'flutter pub get'."
    exit 1
}

$config   = Get-Content -Raw $configFile | ConvertFrom-Json
$packages = @($config.packages)
$entries  = [System.Collections.Generic.List[object]]::new()

foreach ($pkg in $packages) {
    $name    = [string]$pkg.name
    $rootUri = [string]$pkg.rootUri

    if ($rootUri -match '^file://') {
        $rootDir = [Uri]::new($rootUri).LocalPath
    } else {
        $base    = [Uri]::new((Resolve-Path '.dart_tool').Path + '/')
        $rootDir = [Uri]::new($base, $rootUri).LocalPath
    }
    $rootDir = $rootDir -replace '\\', '/'

    if ($rootDir -match '/flutter/packages/' -or
        $rootDir -match '/bin/cache/pkg/'   -or
        $name -eq 'sky_engine') {
        continue
    }
    if (-not (Test-Path $rootDir)) { continue }

    $licenseFiles = Get-ChildItem -Path $rootDir -File -ErrorAction SilentlyContinue |
        Where-Object {
            $n = $_.Name.ToUpperInvariant()
            $n.StartsWith('LICENSE') -or $n.StartsWith('COPYING') -or $n -eq 'UNLICENSE'
        } |
        Sort-Object FullName

    if (-not $licenseFiles) { continue }

    $text = ($licenseFiles | ForEach-Object { Get-Content -Raw $_.FullName }) -join "`n`n"
    $entries.Add([ordered]@{ package = $name; license = $text })
}

$sorted = $entries | Sort-Object { $_.package }

$outPath = $OutFile
$outDir  = Split-Path -Parent $outPath
if ($outDir -and -not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
}

$json = $sorted | ConvertTo-Json -Depth 10
if ($sorted.Count -eq 1) {
    # ConvertTo-Json unwraps single-element arrays; force an array.
    $json = "[$json]"
}
Set-Content -Path $outPath -Value $json -Encoding UTF8

Write-Host "Written $($sorted.Count) licenses -> $outPath"