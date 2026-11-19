# sync-local-clone-record-note.tests.ps1 -- offline tests of the record-note and sync-local-clone actions (v2.34.0).
# Mode: Offline
# SPEC-8.6  concurrent operations / git queue sheet: record-note writes one NOTE row; sync-local-clone failures are written to the sheet
# The sheet is a file-backed fake (SGB_QUEUE_FAKE_FILE); the NAS is the offline fixture (ssh/scp stubs). Nothing leaves the machine.
# ASCII only. PS 5.1 compatible.
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'fixtures\offline-fixture.ps1')
$assetDir = Split-Path $PSScriptRoot -Parent
$backend = Join-Path $assetDir 'synology-git-backend.ps1'
$module = Join-Path $assetDir 'git-queue-sheet.ps1'
$u8 = [Text.UTF8Encoding]::new($false)
$fails = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') {
    if ($ok) { Write-Output "  ok   $name" } else { Write-Output "  FAIL $name $detail"; $script:fails++ }
}
function Txt($r) { return ($r.Output -join ' | ') }
function Get-Result($r) {
    $l = @($r.Output | Where-Object { $_ -match '^\s*\{.*"status"' }) | Select-Object -Last 1
    if (-not $l) { return $null }
    try { return ($l | ConvertFrom-Json) } catch { return $null }
}
. $module
$QL = $script:SgbQL
function Read-Sheet([string]$Path) {
    $out = New-Object System.Collections.ArrayList
    if (-not (Test-Path -LiteralPath $Path)) { return , $out }
    $j = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8) | ConvertFrom-Json
    foreach ($row in $j.values) {
        $c = @(@($row) | ForEach-Object { [string]$_ })
        $raw = $c.Count
        while ($c.Count -lt 13) { $c += '' }
        if ($c[0] -eq $QL.Header[0]) { continue }
        [void]$out.Add([pscustomobject]@{ Token = $c[0]; Repo = $c[2]; Action = $c[3]; Status = $c[4]; Result = $c[7]
                Summary = $c[8]; Detail = $c[9]; Held = $c[10]; Note = $c[11]; Version = $c[12]; RawCount = $raw })
    }
    return , $out
}

# ======================= describe / ValidateSet (criteria 1, 9) =======================
$src = [IO.File]::ReadAllText($backend)
$vs = [regex]::Match($src, "\[ValidateSet\(([^)]*)\)\]\s*\[string\]\`$Action").Groups[1].Value
Check 'D1 ValidateSet has record-note' ($vs -match "'record-note'")
$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" } -Name 'rn'
try {
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action describe
    $t = Txt $r
    Check 'D2 describe capabilities list record-note' ($t -match 'record-note') $t

    # ======================= record-note (criteria 2-4) =======================
    $sheet = Join-Path $fx.Root 'rn-sheet.json'
    $backlog = Join-Path $fx.Root 'rn-backlog.jsonl'
    $qe = @{ SGB_QUEUE_FAKE_FILE = $sheet; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = $backlog; SGB_QUEUE_NOTE = 'job-n' }
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action record-note -BackendArgs @('-Summary', 'reset went wrong', '-Detail', 'clone went back to an old commit') -Env $qe
    $rows = Read-Sheet $sheet
    $notes = @($rows | Where-Object { $_.Action -eq 'record-note' })
    Check 'N1 record-note exits 0 with COMPLETED' ($r.ExitCode -eq 0 -and (Get-Result $r).status -eq 'COMPLETED') "exit=$($r.ExitCode) $(Txt $r)"
    Check 'N2 exactly one NOTE row' ($notes.Count -eq 1 -and $notes[0].Result -match '^NOTE') "n=$($notes.Count)"
    $n = if ($notes.Count -ge 1) { $notes[0] } else { $null }
    Check 'N3 row has 13 cells and status done' ($n -and $n.RawCount -eq 13 -and $n.Status -eq $QL.Done)
    Check 'N4 I is the summary and J the detail' ($n -and $n.Summary -eq 'reset went wrong' -and $n.Detail -eq 'clone went back to an old commit') "I=$($n.Summary) J=$($n.Detail)"
    Check 'N5 L is SGB_QUEUE_NOTE and M the version' ($n -and $n.Note -eq 'job-n' -and $n.Version -eq $script:SgbQVersion) "L=$($n.Note) M=$($n.Version)"
    Check 'N6 K is a UTC timestamp' ($n -and $n.Held -match '^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ$') "K=$($n.Held)"

    # secrets masked
    $sheet2 = Join-Path $fx.Root 'rn-sheet2.json'
    $qe2 = @{ SGB_QUEUE_FAKE_FILE = $sheet2; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fx.Root 'rn-backlog2.jsonl') }
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action record-note -BackendArgs @('-Summary', 'login password=hunter2 failed', '-Detail', 'used token: abc123 on host') -Env $qe2
    $raw2 = if (Test-Path $sheet2) { [IO.File]::ReadAllText($sheet2) } else { '' }
    $n2 = @(Read-Sheet $sheet2 | Where-Object { $_.Action -eq 'record-note' })
    Check 'M1 secrets are not in the sheet' ($n2.Count -eq 1 -and $raw2 -notmatch 'hunter2' -and $raw2 -notmatch 'abc123') $raw2
    Check 'M2 masked markers present' ($n2.Count -eq 1 -and $n2[0].Summary -match 'password=\*\*\*' -and $n2[0].Detail -match 'token: \*\*\*')

    # missing arguments
    $sheet3 = Join-Path $fx.Root 'rn-sheet3.json'
    $qe3 = @{ SGB_QUEUE_FAKE_FILE = $sheet3; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = (Join-Path $fx.Root 'rn-backlog3.jsonl') }
    $r1 = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action record-note -BackendArgs @('-Detail', 'only detail') -Env $qe3
    $r2 = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action record-note -BackendArgs @('-Summary', 'only summary') -Env $qe3
    $cnt3 = @(Read-Sheet $sheet3 | Where-Object { $_.Action -eq 'record-note' }).Count
    Check 'A1 missing -Summary refused non-zero' ($r1.ExitCode -ne 0 -and (Get-Result $r1).code -eq 'ARGUMENT_INVALID') "exit=$($r1.ExitCode) $(Txt $r1)"
    Check 'A2 missing -Detail refused non-zero' ($r2.ExitCode -ne 0 -and (Get-Result $r2).code -eq 'ARGUMENT_INVALID') "exit=$($r2.ExitCode) $(Txt $r2)"
    Check 'A3 no row written on refusal' ($cnt3 -eq 0) "rows=$cnt3"

    # sheet down -> backlog, no throw
    $bl4 = Join-Path $fx.Root 'rn-backlog4.jsonl'
    $qe4 = @{ SGB_QUEUE_FAKE_FILE = (Join-Path $fx.Root 'rn-sheet4.json'); SGB_QUEUE_FAKE_FAIL = '1'; SGB_QUEUE_POLL_SEC = '1'; SGB_QUEUE_BACKLOG = $bl4 }
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action record-note -BackendArgs @('-Summary', 'down case', '-Detail', 'sheet unreachable') -Env $qe4
    $blTxt = if (Test-Path $bl4) { [IO.File]::ReadAllText($bl4) } else { '' }
    Check 'S1 sheet down does not fail the caller, code SHEET_DOWN' ($r.ExitCode -eq 0 -and (Get-Result $r).code -eq 'SHEET_DOWN') "exit=$($r.ExitCode) $(Txt $r)"
    Check 'S2 the note went to the backlog' ($blTxt -match 'record-note' -and $blTxt -match 'down case') $blTxt

    # queue off
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action record-note -BackendArgs @('-Summary', 's', '-Detail', 'd') -Env @{ SGB_QUEUE = 'off' }
    Check 'Q1 queue off is BLOCKED QUEUE_OFF, not an exception' ((Get-Result $r).code -eq 'QUEUE_OFF' -and (Get-Result $r).status -eq 'BLOCKED') "exit=$($r.ExitCode) $(Txt $r)"
} finally { Remove-OfflineFixture $fx }

if ($fails -gt 0) { Write-Output "sync-local-clone-record-note.tests: $fails FAIL"; exit 1 }
Write-Output 'sync-local-clone-record-note.tests: all ok'
exit 0
