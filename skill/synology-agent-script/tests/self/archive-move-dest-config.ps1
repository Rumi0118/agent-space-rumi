#requires -Version 5.1
# Regression check: archive-move with a config.json that lacks archiveShareRoot no longer
# dies with the opaque "LiteralPath is null" binding error, and an empty archiveShareRoot
# (with no -DestShare) fails with a message that names archiveShareRoot and -DestShare.
# Runs the script as a child process against a throwaway temp config and temp folder.
# The missing-field case is skipped when the default share is reachable from this machine,
# because archive-move would then really copy to it.
$ErrorActionPreference = 'Stop'

$scriptPath = (Resolve-Path (Join-Path $PSScriptRoot '..\..\script\synology-agent-script.ps1')).Path
. $scriptPath -Action describe | Out-Null
$defaults = New-DefaultConfig

$failures = @()
$root = Join-Path $env:TEMP ("archive-move-dest-config-" + [guid]::NewGuid().ToString('N'))
$work = Join-Path $root 'work'
$victim = Join-Path $work 'victim'
New-Item -ItemType Directory -Force -Path $victim | Out-Null
Set-Content -LiteralPath (Join-Path $victim 'a.txt') -Value 'x'

function Invoke-Archive([string]$ConfigFile) {
    $ErrorActionPreference = 'Continue'
    Push-Location -LiteralPath $root
    try {
        $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -Action archive-move -LocalPath $victim -ConfigPath $ConfigFile 2>&1 | Out-String
        return [pscustomobject]@{ Code = $LASTEXITCODE; Text = $out }
    } finally { Pop-Location }
}

try {
    # Case A: config lacking archiveShareRoot.
    if (-not (Test-Path -LiteralPath $defaults['archiveShareRoot'])) {
        $a = [ordered]@{}
        foreach ($k in $defaults.Keys) { if ($k -ne 'archiveShareRoot') { $a[$k] = $defaults[$k] } }
        $pa = Join-Path $root 'missing.json'
        [IO.File]::WriteAllText($pa, ($a | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
        $r = Invoke-Archive $pa
        if ($r.Text -match 'LiteralPath') { $failures += "caseA: opaque LiteralPath error still surfaces: $($r.Text.Trim())" }
        if ($r.Text -notmatch 'not reachable') { $failures += "caseA: expected a 'not reachable' message, got: $($r.Text.Trim())" }
    }

    # Case B: empty archiveShareRoot, no -DestShare.
    $b = [ordered]@{}
    foreach ($k in $defaults.Keys) { $b[$k] = $defaults[$k] }
    $b['archiveShareRoot'] = ''
    $pb = Join-Path $root 'empty.json'
    [IO.File]::WriteAllText($pb, ($b | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
    $r = Invoke-Archive $pb
    if ($r.Text -match 'LiteralPath') { $failures += "caseB: opaque LiteralPath error surfaces: $($r.Text.Trim())" }
    if ($r.Text -notmatch 'archiveShareRoot') { $failures += "caseB: message does not name archiveShareRoot: $($r.Text.Trim())" }
    if ($r.Text -notmatch '-DestShare') { $failures += "caseB: message does not mention -DestShare: $($r.Text.Trim())" }
    if (-not (Test-Path -LiteralPath $victim)) { $failures += "caseB: local folder was removed despite the failure" }
} finally {
    Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] archive-move-dest-config"
exit 0
