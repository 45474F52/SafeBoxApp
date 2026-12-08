# Проверяет, какие пакеты из pubspec.yaml не используются в lib/
# Запуск: .\check-unused-packages.ps1
# Опционально: .\check-unused-packages.ps1 -PubspecPath "путь\к\pubspec.yaml" -LibPath "путь\к\lib"

param(
    [string]$PubspecPath = "pubspec.yaml",
    [string]$LibPath = "lib"
)

# ---------- Проверка наличия файлов/каталогов ----------
if (-not (Test-Path $PubspecPath)) {
    Write-Error "Не найден файл: $PubspecPath"
    exit 1
}
if (-not (Test-Path $LibPath)) {
    Write-Error "Не найден каталог: $LibPath"
    exit 1
}

# ---------- Чтение pubspec.yaml ----------
$pubspecLines = Get-Content $PubspecPath

# Извлекаем имена пакетов из секций dependencies и dev_dependencies.
$packages = [System.Collections.Generic.List[string]]::new()
$currentSection = $null
$sectionIndent = -1

foreach ($line in $pubspecLines) {
    # Пропускаем пустые строки и комментарии
    if ($line -match '^\s*$' -or $line -match '^\s*#') { continue }

    # Определяем начало секции dependencies / dev_dependencies
    if ($line -match '^(\s*)(dependencies|dev_dependencies)\s*:\s*$') {
        $currentSection = $Matches[2]
        $sectionIndent = $Matches[1].Length
        continue
    }

    # Если мы внутри нужной секции
    if ($currentSection) {
        $indent = ($line -replace '^(\s*).*', '$1').Length

        # Если отступ меньше или равен отступу секции — секция закончилась
        if ($indent -le $sectionIndent) {
            $currentSection = $null
            continue
        }

        # Строка вида "  package_name:" или "  package_name: ^1.0.0"
        if ($line -match '^\s+([A-Za-z0-9_]+)\s*:') {
            $pkg = $Matches[1]
            if ($pkg -eq 'sdk') { continue }
            if (-not $packages.Contains($pkg)) {
                $packages.Add($pkg)
            }
        }
    }
}

if ($packages.Count -eq 0) {
    Write-Warning "Не удалось извлечь пакеты из $PubspecPath"
    exit 0
}

Write-Host "Найдено пакетов в pubspec.yaml: $($packages.Count)" -ForegroundColor Cyan
Write-Host "Поиск использования в каталоге: $LibPath" -ForegroundColor Cyan
Write-Host ""

# ---------- Сбор .dart файлов в lib, исключая сгенерированные ----------
$excludeFilePatterns = @('*.g.dart', '*.freezed.dart', '*.gr.dart', '*.mocks.dart', '*.config.dart')
$excludeDirRegex = '\\\.dart_tool\\|\\build\\|\\\.idea\\|\\\.widget_preview\\'

$dartFiles = Get-ChildItem -Path $LibPath -Recurse -Filter *.dart -File |
Where-Object {
    $name = $_.Name
    $full = $_.FullName

    # Исключаем сгенерированные файлы
    $isGenerated = $false
    foreach ($pat in $excludeFilePatterns) {
        if ($name -like $pat) { $isGenerated = $true; break }
    }
    if ($isGenerated) { return $false }

    # Исключаем служебные каталоги
    if ($full -match $excludeDirRegex) { return $false }

    return $true
}

Write-Host "Файлов .dart для анализа: $($dartFiles.Count)" -ForegroundColor Cyan
Write-Host ""

# ---------- Пакеты, которые нельзя считать "неиспользуемыми" ----------
# Генераторы кода и инструменты сборки не импортируются через package:...
$alwaysKeep = @(
    'build_runner', 'freezed', 'json_serializable',
    'flutter_launcher_icons', 'flutter_native_splash', 'yaml',
    'flutter_test', 'flutter_lints', 'flutter_localizations',
    'flutter', "local_auth_android", "local_auth_platform_interface"
)

# ---------- Поиск использования ----------
$unused = [System.Collections.Generic.List[string]]::new()
$used = [System.Collections.Generic.List[string]]::new()
$keptByRule = [System.Collections.Generic.List[string]]::new()

foreach ($pkg in $packages) {
    if ($alwaysKeep -contains $pkg) {
        $keptByRule.Add($pkg)
        continue
    }

    # Ищем "package:<pkg>/" в собранных файлах
    $pattern = "package:$([regex]::Escape($pkg))/"
    $hits = $dartFiles | Select-String -Pattern $pattern -SimpleMatch:$false -ErrorAction SilentlyContinue

    if ($hits) {
        $used.Add($pkg)
    }
    else {
        $unused.Add($pkg)
    }
}

# ---------- Вывод результатов ----------
Write-Host "===== Используемые пакеты ($($used.Count)) =====" -ForegroundColor Green
$used | Sort-Object | ForEach-Object { Write-Host "  ✓ $_" -ForegroundColor Green }
Write-Host ""

Write-Host "===== Сохранены по правилу (генераторы кода и т.п.) ($($keptByRule.Count)) =====" -ForegroundColor DarkYellow
$keptByRule | Sort-Object | ForEach-Object { Write-Host "  ~ $_" -ForegroundColor DarkYellow }
Write-Host ""

Write-Host "===== Возможно неиспользуемые ($($unused.Count)) =====" -ForegroundColor Yellow
if ($unused.Count -eq 0) {
    Write-Host "  (нет)" -ForegroundColor Gray
}
else {
    $unused | Sort-Object | ForEach-Object { Write-Host "  ? $_" -ForegroundColor Yellow }
}
Write-Host ""

# ---------- Дополнительно: где используется конкретный пакет ----------
# foreach ($pkg in $used) {
#     Write-Host "--- $pkg ---" -ForegroundColor Cyan
#     $dartFiles | Select-String -Pattern "package:$([regex]::Escape($pkg))/" |
#         ForEach-Object { Write-Host "  $($_.Path):$($_.LineNumber)" }
# }