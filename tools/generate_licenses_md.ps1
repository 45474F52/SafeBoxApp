<#
.SYNOPSIS
    Render a Markdown third-party license document from a JSON file.

.DESCRIPTION
    Reads the JSON produced by generate_licenses.ps1 / generate_licenses.sh
    and emits a Markdown document grouped by unique license text.
    License type is detected heuristically from the text (MIT, Apache-2.0,
    BSD-2/3-Clause, MPL-2.0, Zlib, Unlicense, Other).

.PARAMETER InputJson
    Path to third_party_licenses.json. Default:
    assets/files/third_party_licenses.json.

.PARAMETER OutputMd
    Path to the output Markdown file. Default: THIRD_PARTY_LICENSES.md.

.PARAMETER Section
    Optional section title to wrap the whole document under (e.g. the
    subproject name). When set, an H1 "Third-Party Licenses — <section>"
    is used; otherwise H1 "Third-Party Licenses".

.EXAMPLE
    cd ..\safebox
    ..\tools\generate_licenses_md.ps1 -Section safebox

.NOTES
    Requires PowerShell 5.1+.
    Exit code 0 on success; 1 on error.
#>
param(
    [string]$InputJson  = 'assets/files/third_party_licenses.json',
    [string]$OutputMd   = 'THIRD_PARTY_LICENSES.md',
    [string]$Section    = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path $InputJson)) {
    Write-Error "Input not found: $InputJson"
    exit 1
}

function Normalize-Text([string]$s) {
    if ($null -eq $s) { return '' }
    ($s -replace "`r`n", "`n") -replace '\s+', ' '
}

function Get-LicenseName([string]$text) {
    $t = $text.ToLowerInvariant()
    if ([string]::IsNullOrEmpty($t)) { return 'Unknown' }
    if ($t.Contains('apache license') -and $t.Contains('version 2.0')) { return 'Apache-2.0' }
    if ($t.Contains('mozilla public license') -and $t.Contains('version 2.0')) { return 'MPL-2.0' }
    if ($t.Contains('permission is hereby granted, free of charge')) { return 'MIT' }
    if ($t.Contains('redistribution and use in source and binary forms')) {
        if ($t.Contains('neither the name')) { return 'BSD-3-Clause' }
        return 'BSD-2-Clause'
    }
    if ($t.Contains('this software is provided') -and $t.Contains('as-is')) { return 'Zlib' }
    if ($t.Contains('the unlicense')) { return 'Unlicense' }
    return 'Other'
}

$raw = Get-Content -Raw $InputJson | ConvertFrom-Json
$entries = @($raw)

$byText  = [ordered]@{}
$rawText = @{}

foreach ($e in $entries) {
    $pkg  = if ($null -ne $e.package) { [string]$e.package } else { '<unknown>' }
    $text = if ($null -ne $e.license) { [string]$e.license } else { '' }
    $norm = Normalize-Text $text
    if (-not $byText.Contains($norm)) {
        $byText[$norm] = [System.Collections.Generic.List[string]]::new()
        $rawText[$norm] = $text.Trim()
    }
    $byText[$norm].Add($pkg)
}

$nameCounts = @{}
$namesByText = @{}
foreach ($norm in $byText.Keys) {
    $detected = Get-LicenseName $rawText[$norm]
    $c = if ($nameCounts.ContainsKey($detected)) { $nameCounts[$detected] } else { 0 }
    $nameCounts[$detected] = $c + 1
    if ($c -eq 0) { $namesByText[$norm] = $detected }
    else          { $namesByText[$norm] = '{0} ({1})' -f $detected, ($c + 1) }
}

$groups = @()
foreach ($norm in $byText.Keys) {
    $firstPkg = ($byText[$norm] | Sort-Object)[0]
    $groups += [pscustomobject]@{
        Norm     = $norm
        SortKey  = ('{0}|{1}' -f $namesByText[$norm], $firstPkg)
        Packages = $byText[$norm]
    }
}
$groups = $groups | Sort-Object SortKey

$title = 'Third-Party Licenses'
if ($Section) { $title = 'Third-Party Licenses — {0}' -f $Section }

$sb = [System.Text.StringBuilder]::new()
[void]$sb.AppendLine(('# {0}' -f $title))
[void]$sb.AppendLine()
[void]$sb.AppendLine(
    'SafeBox includes the third-party packages listed below. ' +
    'Each license text is reproduced verbatim in the corresponding section. ' +
    'This file is generated and must not be edited by hand.')
[void]$sb.AppendLine()
[void]$sb.AppendLine('## Summary')
[void]$sb.AppendLine()
[void]$sb.AppendLine('| License | Packages |')
[void]$sb.AppendLine('|---------|----------|')
foreach ($g in $groups) {
    [void]$sb.AppendLine(('| {0} | {1} |' -f $namesByText[$g.Norm], $g.Packages.Count))
}
[void]$sb.AppendLine()
[void]$sb.AppendLine('## License Texts')
[void]$sb.AppendLine()
foreach ($g in $groups) {
    $pkgs = $g.Packages | Sort-Object | ForEach-Object { '`{0}`' -f $_ }
    [void]$sb.AppendLine(('### {0}' -f $namesByText[$g.Norm]))
    [void]$sb.AppendLine()
    [void]$sb.AppendLine(('**Packages:** {0}' -f ($pkgs -join ', ')))
    [void]$sb.AppendLine()
    [void]$sb.AppendLine('````text')
    [void]$sb.AppendLine($rawText[$g.Norm])
    [void]$sb.AppendLine('````')
    [void]$sb.AppendLine()
}

$outDir = Split-Path -Parent $OutputMd
if ($outDir -and -not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
}
Set-Content -Path $OutputMd -Value $sb.ToString() -Encoding UTF8

Write-Host ('Wrote {0} ({1} packages, {2} unique license texts)' -f `
    $OutputMd, $entries.Count, $groups.Count)