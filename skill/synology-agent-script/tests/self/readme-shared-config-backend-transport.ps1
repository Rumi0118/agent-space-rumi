#requires -Version 5.1
# README bullet coverage (synology-agent-script README #4): all actions share a
# single config file and SSH transport is handled by synology-git-backend.ps1.
# Static inspection only. Portable via $PSScriptRoot.
$ErrorActionPreference = 'Stop'

$scriptPath = Join-Path $PSScriptRoot '..\..\script\synology-agent-script.ps1'
$src = Get-Content -Raw -LiteralPath $scriptPath
$failures = @()

# Exactly one config-path resolver, rooted at synology-agent-script\config.json.
$resolvers = [regex]::Matches($src, '(?m)^function Get-DefaultConfigPath\b')
if ($resolvers.Count -ne 1) { $failures += "expected exactly 1 Get-DefaultConfigPath, found $($resolvers.Count)" }
if ($src -notmatch "synology-agent-script\\config\.json") { $failures += "default config path is not synology-agent-script\config.json" }

# Only the one config file name is referenced as a config source.
$cfgNames = [regex]::Matches($src, "[A-Za-z0-9_\-]+\.json") | ForEach-Object { $_.Value } | Sort-Object -Unique
$unexpected = @($cfgNames | Where-Object { $_ -notin @('config.json','filemap.json') })
# filemap.json is the git-sync-upload-ahead temp payload (not a config source); flag any other *.json literal.
if ($unexpected.Count -gt 0) { $failures += ("additional *.json literal(s) in script (possible second config source): " + ($unexpected -join ', ')) }

# Backend invocation goes through Invoke-Backend, which injects identity from the shared config.
$m = [regex]::Match($src, '(?s)function Invoke-Backend\s*\{(.*?)\r?\n\}')
if (-not $m.Success) {
    $failures += "could not locate Invoke-Backend"
} else {
    $b = $m.Groups[1].Value
    foreach ($k in @('RemoteHost','Port','SshUser','SshKey','RemoteRoot')) {
        if ($b -notmatch ($k + '\s*=\s*\$cfg\.')) { $failures += "Invoke-Backend does not source $k from the shared config" }
    }
    if ($b -notmatch 'synologyGitBackendPath') { $failures += "Invoke-Backend does not resolve the backend via synologyGitBackendPath" }
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] readme-shared-config-backend-transport"
exit 0
