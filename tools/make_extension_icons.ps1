<#
.SYNOPSIS
    Generate browser-extension icons (16, 48, 128 px) from a source PNG.

.DESCRIPTION
    Reads a single source PNG (default: safebox/assets/icons/app_icon.png),
    scales it to the standard browser-extension icon sizes (16, 48 and 128
    pixels) with high-quality bicubic interpolation, preserves aspect ratio
    (letterboxed onto a transparent square canvas) and writes the results
    to the output directory as icon16.png, icon48.png and icon128.png.

    The output directory is created if it does not exist.

.PARAMETER Source
    Path to the source PNG image. Defaults to
    ..\safebox\assets\icons\app_icon.png relative to this script.

.PARAMETER OutDir
    Directory where icon16.png, icon48.png and icon128.png are written.
    Defaults to ..\browser_extension\icons relative to this script.

.EXAMPLE
    .\tools\make_extension_icons.ps1
    Generate icons using the default source and output paths.

.EXAMPLE
    .\tools\make_extension_icons.ps1 -Source .\logo.png -OutDir .\ext\icons
    Generate icons from a custom source into a custom directory.

.NOTES
    Requires Windows PowerShell 5.1+ (uses System.Drawing).
    Exit code 0 on success; non-zero on error (missing source, bad image).
#>
param(
    [string]$Source = "$PSScriptRoot\..\safebox\assets\icons\app_icon.png",
    [string]$OutDir = "$PSScriptRoot\..\browser_extension\icons"
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$src = (Resolve-Path $Source).Path
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$image = [System.Drawing.Image]::FromFile($src)
try {
    foreach ($size in 16, 48, 128) {
        $bmp = New-Object System.Drawing.Bitmap($size, $size)
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        try {
            $g.Clear([System.Drawing.Color]::Transparent)
            $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
            $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
            $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality

            $scale = [Math]::Min($size / $image.Width, $size / $image.Height)
            $w = [int][Math]::Round($image.Width * $scale)
            $h = [int][Math]::Round($image.Height * $scale)
            $x = [int](($size - $w) / 2)
            $y = [int](($size - $h) / 2)
            $g.DrawImage($image, $x, $y, $w, $h)
        }
        finally { $g.Dispose() }

        $path = Join-Path $OutDir "icon$size.png"
        $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
        $bmp.Dispose()
        Write-Host "OK $path"
    }
}
finally { $image.Dispose() }