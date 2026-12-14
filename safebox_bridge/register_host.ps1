param(
  [Parameter(Mandatory = $true)][string]$ExtensionId,
  [string]$BridgePath = "$PSScriptRoot\safebox_bridge.exe",
  [string]$ManifestPath = "$PSScriptRoot\com.safebox.bridge.json"
)
$ErrorActionPreference = 'Stop'
$BridgePath = (Resolve-Path $BridgePath).Path

$manifest = [ordered]@{
  name           = 'com.safebox.bridge'
  description    = 'SafeBox Autofill Bridge'
  path           = $BridgePath
  type           = 'stdio'
  allowed_origins = @("chrome-extension://$ExtensionId/")
} | ConvertTo-Json -Depth 5

Set-Content -Path $ManifestPath -Value $manifest -Encoding UTF8
reg add "HKCU\Software\Google\Chrome\NativeMessagingHosts\com.safebox.bridge" `
  /ve /t REG_SZ /d "$ManifestPath" /f | Out-Null

Write-Host "SafeBox native host registered for extension $ExtensionId"
Write-Host "Manifest: $ManifestPath"