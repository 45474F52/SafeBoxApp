<#
.SYNOPSIS
  Collect selected SafeBox files into one text dump for review.
.EXAMPLE
  .\make-dump.ps1 -Root . -OutFile dump_refactor.txt -Numbers
#>
[CmdletBinding()]
param(
    [string]$Root = '.',
    [string]$OutFile = 'dump_refactor.txt',
    [switch]$Numbers,
    [switch]$Clipboard
)

$ErrorActionPreference = 'Stop'
$rootPath = (Resolve-Path -LiteralPath $Root).Path

$targets = @(
    'lib/domain/entities/bank_card.dart',
    'lib/domain/entities/secure_note.dart',
    'lib/domain/entities/identity.dart',
    'lib/domain/entities/vault_item.dart',
    'lib/domain/entities/vault_entity_type.dart',
    'lib/domain/repositories/history_repository.dart',
    'lib/domain/repositories/cards_repository.dart',
    'lib/domain/repositories/notes_repository.dart',
    'lib/domain/repositories/identities_repository.dart',

    'lib/data/repositories/vault_item_repository_base.dart',
    'lib/data/repositories/history_repository_impl.dart',
    'lib/data/repositories/cards_repository_impl.dart',
    'lib/data/repositories/notes_repository_impl.dart',
    'lib/data/repositories/identities_repository_impl.dart',

    'lib/core/error/*.dart',
    'lib/core/logging/*.dart',
    'lib/core/utils/sensitive.dart',

    'lib/shared/widgets/app_password_field.dart',
    'lib/shared/widgets/app_text_field.dart',
    'lib/shared/widgets/tags_field.dart',
    'lib/shared/widgets/unsaved_changes_dialog.dart',

    'lib/features/history/application/history_list_state.dart',
    'lib/features/history/presentation/history_list_screen.dart',

    'lib/main.dart',
    'lib/app/app.dart',
    'lib/app/router/app_shell.dart',
    'lib/app/providers/*.dart'
)

foreach ($feature in @('cards', 'notes', 'identities')) {
    $targets += "lib/features/$feature/*.dart"
}
$targets += 'lib/features/auth/*.dart'
$targets += 'lib/features/settings/*.dart'
$targets += 'lib/features/import_export/*.dart'
$targets += 'lib/features/recovery/*.dart'

$excludePattern = '\.(freezed|g|config|gr)\.dart$'

$files = New-Object System.Collections.Generic.List[System.IO.FileInfo]
$seen = @{}
$missing = New-Object System.Collections.Generic.List[string]

foreach ($t in $targets) {
    $full = Join-Path $rootPath $t
    if ($t -match '[\*\?]') {
        $parent = Split-Path -Parent $full
        if (-not (Test-Path -LiteralPath $parent)) { $missing.Add($t); continue }
        $found = Get-ChildItem -LiteralPath $parent -Filter (Split-Path -Leaf $full) -File -Recurse -ErrorAction SilentlyContinue |
                 Where-Object { $_.Name -notmatch $excludePattern }
        if (-not $found) { $missing.Add($t); continue }
    }
    else {
        if (-not (Test-Path -LiteralPath $full)) { $missing.Add($t); continue }
        $found = Get-Item -LiteralPath $full
    }
    foreach ($f in $found) {
        if ($f.Name -match $excludePattern) { continue }
        if ($seen.ContainsKey($f.FullName)) { continue }
        $seen[$f.FullName] = $true
        $files.Add($f)
    }
}

$sorted = @($files | Sort-Object FullName)
$sb = New-Object System.Text.StringBuilder
function Add-Line([string]$s) { [void]$sb.AppendLine($s) }

Add-Line '# SafeBox dump'
Add-Line ("# Root: {0}" -f $rootPath)
Add-Line ("# Generated: {0}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))
Add-Line ("# Files: {0}" -f $sorted.Count)
Add-Line ''
Add-Line '## INDEX'
$i = 0
foreach ($f in $sorted) {
    $i++
    $rel = $f.FullName.Substring($rootPath.Length).TrimStart('\', '/') -replace '\\', '/'
    $lc = @(Get-Content -LiteralPath $f.FullName -Encoding UTF8).Count
    Add-Line ("{0,3}. {1}  ({2} lines, {3} bytes)" -f $i, $rel, $lc, $f.Length)
}
if ($missing.Count -gt 0) {
    Add-Line ''
    Add-Line '## NOT FOUND (check paths)'
    foreach ($m in $missing) { Add-Line ("  - {0}" -f $m) }
}
Add-Line ''

$i = 0
foreach ($f in $sorted) {
    $i++
    $rel = $f.FullName.Substring($rootPath.Length).TrimStart('\', '/') -replace '\\', '/'
    Add-Line ("// === FILE [{0}/{1}]: {2} ===" -f $i, $sorted.Count, $rel)
    $lines = @(Get-Content -LiteralPath $f.FullName -Encoding UTF8)
    if ($Numbers) {
        $n = 0
        foreach ($line in $lines) { $n++; Add-Line ("{0,4}| {1}" -f $n, $line) }
    }
    else {
        foreach ($line in $lines) { Add-Line $line }
    }
    Add-Line ("// === END: {0} ===" -f $rel)
    Add-Line ''
}

$outPath = if ([System.IO.Path]::IsPathRooted($OutFile)) { $OutFile } else { Join-Path (Get-Location).Path $OutFile }
[System.IO.File]::WriteAllText($outPath, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))

if ($Clipboard) {
    try { Set-Clipboard -Value $sb.ToString(); Write-Host 'Copied to clipboard.' }
    catch { Write-Warning 'Clipboard unavailable (needs STA session).' }
}

$size = (Get-Item -LiteralPath $outPath).Length
Write-Host ("Done: {0}" -f $outPath)
Write-Host ("Files: {0} | Size: {1:N0} bytes (~{2:N0} tokens)" -f $sorted.Count, $size, ($size / 4))
if ($missing.Count -gt 0) { Write-Warning ("Not found: {0}" -f ($missing -join ', ')) }