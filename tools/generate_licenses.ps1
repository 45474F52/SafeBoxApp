<#
.SYNOPSIS
    Collect third-party license texts from all SafeBox subprojects into one JSON.

.DESCRIPTION
    Walks every Dart/Flutter subproject under ProjectRoot (default: the
    parent of this tools/ directory, i.e. SafeBoxApp), reads its
    .dart_tool/package_config.json, collects LICENSE / COPYING / UNLICENSE
    files from each resolved package root, and writes a single JSON array:

      [ { "package": "<name>", "license": "<text>" }, ... ]

    Packages are deduplicated by package name; if the same package is
    resolved in more than one subproject, the first occurrence wins.

    Flutter SDK packages (paths containing /flutter/packages/ or
    /bin/cache/pkg/, and sky_engine) are skipped.

    The output is written to safebox/assets/files/third_party_licenses.json
    by default, regardless of the current working directory.

.PARAMETER ProjectRoot
    Root directory containing the subprojects. Default: parent of this
    script directory (i.e. SafeBoxApp).

.PARAMETER Subprojects
    Subproject folder names under ProjectRoot. Default: safebox, safebox_bridge.
    Subprojects without pubspec.yaml or without .dart_tool/package_config.json
    are skipped with a warning.

.PARAMETER OutFile
    Output JSON path. Default: <ProjectRoot>\safebox\assets\files\third_party_licenses.json.

.EXAMPLE
    .\tools\generate_licenses.ps1
    Collect licenses from safebox and safebox_bridge into
    safebox\assets\files\third_party_licenses.json.

.EXAMPLE
    .\tools\generate_licenses.ps1 -Subprojects safebox -OutFile .\tmp\lic.json

.NOTES
    Requires PowerShell 5.1+.
    Run 'flutter pub get' in each subproject first so that
    .dart_tool/package_config.json exists.
    Exit code 0 on success; 1 on error.
#>
param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [string[]]$Subprojects = @('safebox', 'safebox_bridge'),
    [string]$OutFile = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($OutFile)) {
    $OutFile = Join-Path $ProjectRoot 'safebox\assets\files\third_party_licenses.json'
}
$OutFile = [System.IO.Path]::GetFullPath($OutFile)

function Get-PackageLicenses {
    param([string]$PackageConfigPath)

    $configFile = Get-Item -LiteralPath $PackageConfigPath
    $config     = Get-Content -Raw -LiteralPath $configFile.FullName | ConvertFrom-Json
    $packages   = @($config.packages)
    $result     = [System.Collections.Generic.List[object]]::new()

    foreach ($pkg in $packages) {
        $name    = [string]$pkg.name
        $rootUri = [string]$pkg.rootUri

        if ($rootUri -match '^file://') {
            $rootDir = [Uri]::new($rootUri).LocalPath
        } else {
            $base    = [Uri]::new($configFile.DirectoryName + [System.IO.Path]::DirectorySeparatorChar)
            $rootDir = [Uri]::new($base, $rootUri).LocalPath
        }
        $rootDir = $rootDir -replace '\\', '/'

        if ($rootDir -match '/flutter/packages/' -or
            $rootDir -match '/bin/cache/pkg/'   -or
            $name -eq 'sky_engine') {
            continue
        }
        if (-not (Test-Path -LiteralPath $rootDir)) { continue }

        $licenseFiles = Get-ChildItem -LiteralPath $rootDir -File -ErrorAction SilentlyContinue |
            Where-Object {
                $n = $_.Name.ToUpperInvariant()
                $n.StartsWith('LICENSE') -or $n.StartsWith('COPYING') -or $n -eq 'UNLICENSE'
            } |
            Sort-Object FullName

        if (-not $licenseFiles) { continue }

        $text = ($licenseFiles | ForEach-Object { Get-Content -Raw -LiteralPath $_.FullName }) -join "`n`n"
        $result.Add([ordered]@{ package = $name; license = $text })
    }
    return $result
}

$byName = [ordered]@{}
$scannedProjects = 0

foreach ($sub in $Subprojects) {
    $subDir = Join-Path $ProjectRoot $sub
    if (-not (Test-Path -LiteralPath $subDir)) {
        Write-Warning ('Subproject not found: {0} (skipped)' -f $subDir)
        continue
    }
    $pubspec = Join-Path $subDir 'pubspec.yaml'
    if (-not (Test-Path -LiteralPath $pubspec)) {
        Write-Warning ('pubspec.yaml not found in {0} (skipped)' -f $subDir)
        continue
    }
    $cfgPath = Join-Path $subDir '.dart_tool\package_config.json'
    if (-not (Test-Path -LiteralPath $cfgPath)) {
        Write-Warning ('package_config.json not found in {0}; run ''flutter pub get'' (skipped)' -f $subDir)
        continue
    }

    Write-Host ('Scanning {0}' -f $sub)
    $entries = Get-PackageLicenses -PackageConfigPath $cfgPath
    foreach ($e in $entries) {
        if (-not $byName.Contains($e.package)) {
            $byName[$e.package] = $e.license
        }
    }
    $scannedProjects++
}

if ($scannedProjects -eq 0) {
    Write-Error 'No subprojects with package_config.json were found.'
    exit 1
}

$sorted = @()
foreach ($k in ($byName.Keys | Sort-Object)) {
    $sorted += [ordered]@{ package = $k; license = $byName[$k] }
}

$outDir = Split-Path -Parent $OutFile
if ($outDir -and -not (Test-Path -LiteralPath $outDir)) {
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
}

$json = ConvertTo-Json -InputObject $sorted -Depth 10
if ($sorted.Count -eq 1) {
    $json = '[' + $json + ']'
}
Set-Content -Path $OutFile -Value $json -Encoding UTF8

Write-Host ('Written {0} licenses from {1} subproject(s) -> {2}' -f `
    $sorted.Count, $scannedProjects, $OutFile)