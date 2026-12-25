<#
.SYNOPSIS
    Register the SafeBox native messaging host for Chrome/Chromium.

.DESCRIPTION
    Writes the native messaging host manifest (com.safebox.bridge.json) and
    registers it in the Windows registry under
    HKCU\Software\Google\Chrome\NativeMessagingHosts\com.safebox.bridge.

    The manifest points to the bridge executable (default:
    ..\safebox_bridge\build\safebox_bridge.exe relative to this script) and
    allows the given Chrome extension ID to connect to it over stdio.

    The manifest file is written to -ManifestPath (default:
    ..\safebox_bridge\build\com.safebox.bridge.json relative to this script),
    normalized to an absolute path with no ".." segments. The registry value
    stores the absolute path to that manifest.

.PARAMETER ExtensionId
    Chrome extension ID (32 lowercase letters a-p). Required.

.PARAMETER BridgePath
    Path to the native bridge executable. Defaults to
    ..\safebox_bridge\build\safebox_bridge.exe relative to this script.

.PARAMETER ManifestPath
    Where to write the manifest JSON. Defaults to
    ..\safebox_bridge\build\com.safebox.bridge.json relative to this script.

.EXAMPLE
    .\tools\register_host.ps1 -ExtensionId abcdefghijklmnopabcdefghijklmnop
    Register the host using the default bridge path and manifest location.

.EXAMPLE
    .\tools\register_host.ps1 -ExtensionId abcdefghijklmnopabcdefghijklmnop `
        -BridgePath ..\safebox_bridge\build\safebox_bridge.exe `
        -ManifestPath ..\safebox_bridge\build\com.safebox.bridge.json

.NOTES
    Requires Windows PowerShell 5.1+.
    Must be run as the user who will use Chrome (writes to HKCU).
    Exit code 0 on success; non-zero on error.
#>
param(
    [Parameter(Mandatory = $true)][string]$ExtensionId,
    [string]$BridgePath   = "$PSScriptRoot\..\safebox_bridge\build\safebox_bridge.exe",
    [string]$ManifestPath = "$PSScriptRoot\..\safebox_bridge\build\com.safebox.bridge.json"
)

$ErrorActionPreference = 'Stop'

if ($ExtensionId -notmatch '^[a-p]{32}$') {
    Write-Error ('Invalid Chrome extension ID: ''{0}'' (expected 32 chars a-p).' -f $ExtensionId)
    exit 1
}

if (-not (Test-Path $BridgePath)) {
    Write-Error ('Bridge executable not found: {0}' -f $BridgePath)
    exit 1
}
$BridgePath = (Resolve-Path $BridgePath).Path

# Normalize ManifestPath to an absolute path without ".." segments.
$ManifestPath = [System.IO.Path]::GetFullPath($ManifestPath)
$manifestDir  = Split-Path -Parent $ManifestPath
if ($manifestDir -and -not (Test-Path $manifestDir)) {
    New-Item -ItemType Directory -Force -Path $manifestDir | Out-Null
}

$manifest = [ordered]@{
    name            = 'com.safebox.bridge'
    description     = 'SafeBox Autofill Bridge'
    path            = $BridgePath
    type            = 'stdio'
    allowed_origins = @("chrome-extension://$ExtensionId/")
} | ConvertTo-Json -Depth 5

Set-Content -Path $ManifestPath -Value $manifest -Encoding UTF8

reg add "HKCU\Software\Google\Chrome\NativeMessagingHosts\com.safebox.bridge" `
  /ve /t REG_SZ /d "$ManifestPath" /f | Out-Null

Write-Host ('SafeBox native host registered for extension {0}' -f $ExtensionId)
Write-Host ('Bridge:   {0}' -f $BridgePath)
Write-Host ('Manifest: {0}' -f $ManifestPath)