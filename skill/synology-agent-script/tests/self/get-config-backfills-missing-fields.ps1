#requires -Version 5.1
# Regression check: Get-Config backfills fields that are missing (or null) in an older
# config.json with the New-DefaultConfig defaults, in memory only. An existing value is
# never overwritten, an empty-string value is kept as-is (so the caller can report it),
# and the config file on disk is never rewritten. Portable: dot-sources the script via
# $PSScriptRoot and uses its own throwaway temp config.
$ErrorActionPreference = 'Stop'

$scriptPath = Join-Path $PSScriptRoot '..\..\script\synology-agent-script.ps1'
. $scriptPath -Action describe | Out-Null

$failures = @()
$dir = Join-Path $env:TEMP ("get-config-backfill-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $dir | Out-Null
try {
    $defaults = New-DefaultConfig

    # Case 1: old config lacking archiveShareRoot, with a customised port.
    $old = [ordered]@{}
    foreach ($k in $defaults.Keys) { if ($k -ne 'archiveShareRoot') { $old[$k] = $defaults[$k] } }
    $old['port'] = 4242
    $p1 = Join-Path $dir 'old.json'
    $json1 = $old | ConvertTo-Json
    [IO.File]::WriteAllText($p1, $json1, [Text.UTF8Encoding]::new($false))
    $hashBefore = (Get-FileHash -LiteralPath $p1 -Algorithm SHA256).Hash
    $cfg = Get-Config -Path $p1
    if ($cfg.archiveShareRoot -ne $defaults['archiveShareRoot']) {
        $failures += "case1: archiveShareRoot not backfilled -- got: '$($cfg.archiveShareRoot)'"
    }
    if ($cfg.port -ne 4242) { $failures += "case1: existing port value overwritten -- got: $($cfg.port)" }
    if ((Get-FileHash -LiteralPath $p1 -Algorithm SHA256).Hash -ne $hashBefore) {
        $failures += "case1: config file on disk was rewritten"
    }

    # Case 2: field present but null.
    $p2 = Join-Path $dir 'null.json'
    $n = [ordered]@{}
    foreach ($k in $defaults.Keys) { $n[$k] = $defaults[$k] }
    $n['archiveShareRoot'] = $null
    [IO.File]::WriteAllText($p2, ($n | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
    $cfg2 = Get-Config -Path $p2
    if ($cfg2.archiveShareRoot -ne $defaults['archiveShareRoot']) {
        $failures += "case2: null archiveShareRoot not backfilled -- got: '$($cfg2.archiveShareRoot)'"
    }

    # Case 3: empty-string value is kept (deliberate setting), not replaced by the default.
    $p3 = Join-Path $dir 'empty.json'
    $e = [ordered]@{}
    foreach ($k in $defaults.Keys) { $e[$k] = $defaults[$k] }
    $e['archiveShareRoot'] = ''
    [IO.File]::WriteAllText($p3, ($e | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
    $cfg3 = Get-Config -Path $p3
    if ($cfg3.archiveShareRoot -ne '') {
        $failures += "case3: empty-string archiveShareRoot was replaced -- got: '$($cfg3.archiveShareRoot)'"
    }
} finally {
    Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] get-config-backfills-missing-fields"
exit 0
