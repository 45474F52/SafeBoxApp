<#
.SYNOPSIS
    Find packages declared in pubspec.yaml that are not imported anywhere in lib/.

.DESCRIPTION
    Scans one or more pubspec.yaml files, extracts package names from the
    dependencies and dev_dependencies sections, then searches all non-generated
    .dart files under the corresponding lib/ directories for `package:<name>/`
    imports.

    A package is reported as "possibly unused" when no import is found and it is
    not listed in the always-keep set (code generators, build tools, lint/test
    packages, SDK packages, etc.).

    By default the script analyses the current project (SafeBoxApp/safebox) and
    its sibling project (SafeBoxApp/safebox_bridge). Use -Targets to change the
    list, or -PubspecPath / -LibPath to analyse a single project explicitly.

.PARAMETER Targets
    Array of project descriptors. Each item is a hashtable with keys:
      Name     - display name used in the report
      Pubspec  - path to pubspec.yaml
      Lib      - path to the lib directory
    Defaults to the safebox and safebox_bridge projects relative to this script.

.PARAMETER PubspecPath
    Single pubspec.yaml to analyse. Overrides -Targets when provided together
    with -LibPath.

.PARAMETER LibPath
    Single lib/ directory to analyse. Used together with -PubspecPath.

.PARAMETER AlwaysKeep
    Additional package names to always treat as used (e.g. code generators).

.EXAMPLE
    .\check_unused_packages.ps1
    Analyse safebox and safebox_bridge with default paths.

.EXAMPLE
    .\check_unused_packages.ps1 -PubspecPath .\pubspec.yaml -LibPath .\lib
    Analyse a single project.

.EXAMPLE
    .\check_unused_packages.ps1 -Targets @(
        @{ Name = 'app';    Pubspec = '.\pubspec.yaml';    Lib = '.\lib' },
        @{ Name = 'bridge'; Pubspec = '..\safebox_bridge\pubspec.yaml'; Lib = '..\safebox_bridge\lib' }
    )

.NOTES
    Exit code 0 on success (even if unused packages are found).
    Exit code 1 if a required file/directory is missing.
#>
param(
    [hashtable[]]$Targets,
    [string]$PubspecPath,
    [string]$LibPath,
    [string[]]$AlwaysKeep = @()
)

$ErrorActionPreference = 'Stop'

# ---------- Default targets ----------
if (-not $Targets) {
    if ($PubspecPath -or $LibPath) {
        if (-not $PubspecPath -or -not $LibPath) {
            Write-Error "Both -PubspecPath and -LibPath must be provided together."
            exit 1
        }
        $Targets = @(
            @{ Name = 'project'; Pubspec = $PubspecPath; Lib = $LibPath }
        )
    }
    else {
        $root = Split-Path -Parent $PSScriptRoot
        $Targets = @(
            @{ Name = 'safebox';        Pubspec = (Join-Path $root 'safebox\pubspec.yaml');        Lib = (Join-Path $root 'safebox\lib') },
            @{ Name = 'safebox_bridge'; Pubspec = (Join-Path $root 'safebox_bridge\pubspec.yaml'); Lib = (Join-Path $root 'safebox_bridge\lib') }
        )
    }
}

# ---------- Packages that must never be reported as unused ----------
$defaultKeep = @(
    'build_runner', 'freezed', 'json_serializable',
    'flutter_launcher_icons', 'flutter_native_splash', 'yaml',
    'flutter_test', 'flutter_lints', 'flutter_localizations',
    'flutter', 'local_auth_android', 'local_auth_platform_interface'
)
$alwaysKeepSet = [System.Collections.Generic.HashSet[string]]::new(
    [string[]]($defaultKeep + $AlwaysKeep),
    [System.StringComparer]::OrdinalIgnoreCase
)

# ---------- Helpers ----------
function Get-PubspecPackages {
    param([string]$Path)

    $lines = Get-Content $Path
    $packages = [System.Collections.Generic.List[string]]::new()
    $currentSection = $null
    $sectionIndent = -1

    foreach ($line in $lines) {
        if ($line -match '^\s*$' -or $line -match '^\s*#') { continue }

        if ($line -match '^(\s*)(dependencies|dev_dependencies)\s*:\s*$') {
            $currentSection = $Matches[2]
            $sectionIndent = $Matches[1].Length
            continue
        }

        if ($currentSection) {
            $indent = ($line -replace '^(\s*).*', '$1').Length
            if ($indent -le $sectionIndent) {
                $currentSection = $null
                continue
            }
            if ($line -match '^\s+([A-Za-z0-9_]+)\s*:') {
                $pkg = $Matches[1]
                if ($pkg -eq 'sdk') { continue }
                if (-not $packages.Contains($pkg)) { $packages.Add($pkg) }
            }
        }
    }
    return $packages
}

function Get-DartFiles {
    param([string]$LibDir)

    $excludeFilePatterns = @('*.g.dart', '*.freezed.dart', '*.gr.dart', '*.mocks.dart', '*.config.dart')
    $excludeDirRegex = '\\\.dart_tool\\|\\build\\|\\\.idea\\|\\\.widget_preview\\'

    Get-ChildItem -Path $LibDir -Recurse -Filter *.dart -File |
        Where-Object {
            $name = $_.Name
            $full = $_.FullName

            foreach ($pat in $excludeFilePatterns) {
                if ($name -like $pat) { return $false }
            }
            if ($full -match $excludeDirRegex) { return $false }
            return $true
        }
}

# ---------- Main loop ----------
foreach ($target in $Targets) {
    $name        = $target.Name
    $pubspecPath = $target.Pubspec
    $libPath     = $target.Lib

    Write-Host "==================================================" -ForegroundColor DarkCyan
    Write-Host "Project: $name" -ForegroundColor Cyan
    Write-Host "==================================================" -ForegroundColor DarkCyan

    if (-not (Test-Path $pubspecPath)) {
        Write-Warning "pubspec not found: $pubspecPath (skipped)"
        continue
    }
    if (-not (Test-Path $libPath)) {
        Write-Warning "lib directory not found: $libPath (skipped)"
        continue
    }

    $packages = Get-PubspecPackages -Path $pubspecPath
    if ($packages.Count -eq 0) {
        Write-Warning "No packages extracted from $pubspecPath"
        continue
    }

    Write-Host "Packages in pubspec.yaml: $($packages.Count)" -ForegroundColor Cyan

    $dartFiles = Get-DartFiles -LibDir $libPath
    Write-Host ".dart files to analyse:   $($dartFiles.Count)" -ForegroundColor Cyan
    Write-Host ""

    $unused     = [System.Collections.Generic.List[string]]::new()
    $used       = [System.Collections.Generic.List[string]]::new()
    $keptByRule = [System.Collections.Generic.List[string]]::new()

    foreach ($pkg in $packages) {
        if ($alwaysKeepSet.Contains($pkg)) {
            $keptByRule.Add($pkg)
            continue
        }

        $pattern = "package:$([regex]::Escape($pkg))/"
        $hits = $dartFiles | Select-String -Pattern $pattern -ErrorAction SilentlyContinue

        if ($hits) { $used.Add($pkg) } else { $unused.Add($pkg) }
    }

    Write-Host "===== Used ($($used.Count)) =====" -ForegroundColor Green
    $used | Sort-Object | ForEach-Object { Write-Host "  + $_" -ForegroundColor Green }
    Write-Host ""

    Write-Host "===== Kept by rule (code generators, etc.) ($($keptByRule.Count)) =====" -ForegroundColor DarkYellow
    $keptByRule | Sort-Object | ForEach-Object { Write-Host "  ~ $_" -ForegroundColor DarkYellow }
    Write-Host ""

    Write-Host "===== Possibly unused ($($unused.Count)) =====" -ForegroundColor Yellow
    if ($unused.Count -eq 0) {
        Write-Host "  (none)" -ForegroundColor Gray
    }
    else {
        $unused | Sort-Object | ForEach-Object { Write-Host "  ? $_" -ForegroundColor Yellow }
    }
    Write-Host ""
}