#requires -Version 5.1
# Main-entry check (v2.22.1): a local-only action runs from the main script itself with no identity config.
# SKILL.md "Upstream baseline rule" (3) says fetch-upstream-ref needs no remote identity. The helper tests only call
# functions, so an action whose identity handling sits in the main script's own param flow was never run from the entry.
# This test starts the main script as a child process with SGB_CONFIG_PATH pointing at a file that does not exist and
# no identity parameter, and checks (1) fetch-upstream-ref -DryRun is accepted and changes nothing, (2) an action that
# does need an identity (status) still fails with 'Identity config not found', so the exemption stays one action wide.
# Copy this shape for every new action: run it once from the main entry. Local only: no remote is contacted.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$tool = 'synology-git-' + 'backend'
$src = Join-Path $assetRoot ($tool + '.ps1')
if (-not (Test-Path -LiteralPath $src)) { Write-Host "FAIL: $tool.ps1 missing"; exit 1 }
$fail = @()
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('sgbfr-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$missingConfig = Join-Path $tmp 'no-such-dir\config.json'
$repo = Join-Path $tmp 'clone'
New-Item -ItemType Directory -Path $repo | Out-Null

function Invoke-Entry([string[]]$EntryArgs) {
    $prevEAP = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $prevCfg = $env:SGB_CONFIG_PATH
    $env:SGB_CONFIG_PATH = $missingConfig
    try {
        $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $src @EntryArgs 2>&1
        $code = $LASTEXITCODE
    } finally {
        $env:SGB_CONFIG_PATH = $prevCfg
        $ErrorActionPreference = $prevEAP
    }
    return [pscustomobject]@{ Code = $code; Out = (($o | ForEach-Object { "$_" }) -join "`n") }
}

try {
    & git -C $repo init -q 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'git init failed' }
    if (Test-Path -LiteralPath $missingConfig) { throw 'test setup: the config path must not exist' }

    # 1. local-only action, no config, no identity parameter
    $r = Invoke-Entry @('-Action', 'fetch-upstream-ref', '-DryRun', '-LocalRepo', $repo, '-BranchName', 'master')
    if ($r.Out -match 'Identity config not found') { $fail += "fetch-upstream-ref read the identity config: $($r.Out)" }
    if ($r.Code -ne 0) { $fail += "fetch-upstream-ref -DryRun exit $($r.Code): $($r.Out)" }
    if ($r.Out -notmatch 'DRY RUN fetch-upstream-ref') { $fail += "fetch-upstream-ref -DryRun printed no plan line: $($r.Out)" }
    $refs = (& git -C $repo for-each-ref 'refs/sgb' 2>&1 | ForEach-Object { "$_" }) -join ''
    if ($refs) { $fail += "-DryRun created a private ref: $refs" }

    # 2. negative control: an action that needs a remote identity must still ask for it
    $c = Invoke-Entry @('-Action', 'status')
    if ($c.Code -eq 0) { $fail += 'status without any identity exited 0' }
    if ($c.Out -notmatch 'Identity config not found') { $fail += "status without an identity did not report the missing config: $($c.Out)" }
} catch {
    $fail += "test error: $($_.Exception.Message)"
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -ErrorAction SilentlyContinue
}

if ($fail.Count -gt 0) {
    foreach ($f in $fail) { Write-Host "FAIL: $f" }
    exit 1
}
Write-Host 'GREEN: fetch-upstream-ref runs from the main entry with no config and no identity parameter; status still needs one'
exit 0
