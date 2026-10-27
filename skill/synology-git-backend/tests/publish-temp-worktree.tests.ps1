# publish-temp-worktree.tests.ps1
# Mode: Live
# SPEC-8.6  concurrent peer dirty tree, main tree left identical
# Live (disposable /tmp bare + work repo on the NAS): sync-upload-ahead -TempWorktree.
# Covers AC1 AC2 AC3 AC4 AC5 AC6 AC9 of item todo-publish-fallback-temp-worktree-when-nas-tree-dirty-20261007.
# Every case asserts the NAS main working tree `git status --porcelain` is identical before and after.
# ASCII only. Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
$sgbAuditLog = Join-Path ([IO.Path]::GetTempPath()) "sgb-live-audit-$PID.log"   # b12: audit logs never go into the asset directory
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'synology-git-backend.ps1'
$RemoteHost = 'rumi725p.synology.me'; $Port = 23231; $SshUser = 'root'
$SshKey = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
$ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$testRoot = "/tmp/sgb-tw-$ts"; $localDir = Join-Path $env:TEMP "sgb-tw-$ts"
New-Item -ItemType Directory -Force -Path $localDir | Out-Null
$msg = Join-Path $localDir 'msg.txt'
[IO.File]::WriteAllText($msg, "test: temp worktree`n`nCo-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>", [Text.UTF8Encoding]::new($false))
$auditLog = Join-Path $localDir 'tw-audit.log'
$bare = "$testRoot/bare.git"; $work = "$testRoot/work"
$failures = @()
function Invoke-NasSsh([string]$Cmd) {
    $p = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $o = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHost" $Cmd 2>&1 } finally { $ErrorActionPreference = $p }
    return (($o | ForEach-Object { "$_" }) -join "`n").Trim()
}
function Get-MainStatus { Invoke-NasSsh "cd '$work' && git -c core.quotepath=false status --porcelain --untracked-files=all" }
function Reset-Main { Invoke-NasSsh "cd '$work' && git reset -q --hard origin/master && git clean -fdq && git fetch -q origin master" | Out-Null }
function Get-BareFile([string]$path) { Invoke-NasSsh "git --git-dir='$bare' show master:'$path' 2>&1" }
function New-Map($items) {
    $f = Join-Path $localDir ("map-" + [guid]::NewGuid().ToString('N') + '.json')
    [IO.File]::WriteAllText($f, (ConvertTo-Json -InputObject @($items) -Compress), [Text.UTF8Encoding]::new($false)); return $f
}
function Invoke-Sua([string]$map, [string[]]$extra) {
    $p = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $sgbAud = if (@($extra) -contains '-AuditLogPath') { @() } else { @('-AuditLogPath', $sgbAuditLog) }
    try {
        $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -RemoteHost $RemoteHost -Port $Port -SshUser $SshUser -SshKey $SshKey -RemoteRoot $work -Action sync-upload-ahead -FileMapFile $map -MessageFile $msg @sgbAud @extra 2>&1
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $p }
    return [pscustomobject]@{ Code = $code; Out = (($o | ForEach-Object { "$_" }) -join "`n") }
}
function Test-NoWtLeft([string]$name) {
    $n = Invoke-NasSsh "cd '$work' && git worktree list | wc -l"
    if ($n -ne '1') { $script:failures += "$name : git worktree list has $n entries (want 1)" }
    # only worktrees of THIS test repo: another agent's in-flight /tmp/sgb-wt-* (any repo) must not fail this test
    $d = Invoke-NasSsh "grep -l -s '$testRoot/' /tmp/sgb-wt-*/.git 2>/dev/null | wc -l"
    if ($d -ne '0') { $script:failures += "$name : /tmp/sgb-wt-* dirs left: $d" }
}
function Write-Local([string]$name, [string]$text) { $f = Join-Path $localDir $name; [IO.File]::WriteAllText($f, $text, [Text.UTF8Encoding]::new($false)); return $f }

try {
    $hook = "#!/bin/sh`nif [ -f '$bare/failonce' ]; then rm -f '$bare/failonce'; echo injected-reject-once >&2; exit 1; fi`nif [ -f '$bare/failalways' ]; then echo injected-reject-always >&2; exit 1; fi`nexit 0`n"
    $hookLocal = Write-Local 'pre-receive' $hook
    $mk = "mkdir -p '$bare' '$work' && cd '$bare' && git init --bare -q && cd '$work' && git clone -q '$bare' . 2>/dev/null; git config user.email t@t.co && git config user.name t && git checkout -q -B master && mkdir -p a b && echo seed > a/seed.txt && echo st > a/staged.txt && echo old > b/old.txt && echo blk > blocker.txt && git add -A && git commit -q -m seed && git push -q -u origin master"
    Invoke-NasSsh $mk | Out-Null
    & scp -o LogLevel=ERROR -P $Port -i $SshKey $hookLocal "${SshUser}@${RemoteHost}:$bare/hooks/pre-receive" | Out-Null
    Invoke-NasSsh "chmod +x '$bare/hooks/pre-receive'" | Out-Null

    # T0 (AC3): default (no -TempWorktree) + unrelated dirt -> still refused
    Invoke-NasSsh "cd '$work' && echo dirt > unrelated.txt" | Out-Null
    $f0 = Write-Local 'n0.md' 'n0'
    $r = Invoke-Sua (New-Map @(@{ local = $f0; remote = 'docs/n0.md' })) @('-Force')
    if ($r.Code -eq 0 -or $r.Out -notmatch 'refused') { $failures += "T0 default mode must refuse dirty tree (code=$($r.Code))" }
    Reset-Main
    Invoke-NasSsh "cd '$work' && echo dirt > unrelated.txt" | Out-Null

    # T1 (AC1 AC6 AC4): -TempWorktree with unrelated dirt -> success, main tree untouched
    # T5 (orphan prune): leave an orphan worktree registration first
    Invoke-NasSsh "cd '$work' && git worktree add -q --detach /tmp/sgb-wt-orphan$ts origin/master && rm -rf /tmp/sgb-wt-orphan$ts" | Out-Null
    $before = Get-MainStatus
    $f1 = Write-Local 'n1.md' 'n1'
    $r = Invoke-Sua (New-Map @(@{ local = $f1; remote = 'docs/n1.md' })) @('-Force', '-TempWorktree', '-AuditLogPath', $auditLog)
    if ($r.Code -ne 0) { $failures += "T1 expected success, code=$($r.Code): $($r.Out)" }
    if ($r.Out -notmatch 'temp-worktree mode') { $failures += 'T1 output lacks "temp-worktree mode"' }
    if ((Get-BareFile 'docs/n1.md') -ne 'n1') { $failures += 'T1 bare repo missing docs/n1.md' }
    if ((Get-MainStatus) -ne $before) { $failures += 'T1 main status changed' }
    Test-NoWtLeft 'T1(+orphan prune)'
    if (-not (Test-Path $auditLog) -or ((Get-Content $auditLog -Raw) -notmatch '\[temp-worktree\]')) { $failures += 'T1 audit log lacks [temp-worktree] line' }
    Reset-Main

    # T2 (AC2): overlap types are rejected before any scp, naming the file
    $overlaps = @(
        @{ n = 'unstaged'; setup = 'echo mod >> a/seed.txt'; remote = 'a/seed.txt'; del = $null; name = 'a/seed.txt' },
        @{ n = 'staged'; setup = 'echo mod >> a/staged.txt && git add a/staged.txt'; remote = 'a/staged.txt'; del = $null; name = 'a/staged.txt' },
        @{ n = 'untracked'; setup = 'mkdir -p dn && echo u > dn/inner.txt'; remote = 'dn/inner.txt'; del = $null; name = 'dn/inner.txt' },
        @{ n = 'delete-dir-prefix'; setup = 'echo mod >> a/seed.txt'; remote = 'docs/z.md'; del = 'a/'; name = 'a/seed.txt' },
        @{ n = 'rename-old-half'; setup = 'git mv b/old.txt b/new.txt'; remote = 'b/old.txt'; del = $null; name = 'b/old.txt' }
    )
    foreach ($o in $overlaps) {
        Invoke-NasSsh "cd '$work' && $($o.setup)" | Out-Null
        $before = Get-MainStatus
        $fz = Write-Local 'z.md' 'z'
        $extra = @('-Force', '-TempWorktree'); if ($o.del) { $extra += @('-DeletePaths', $o.del) }
        $r = Invoke-Sua (New-Map @(@{ local = $fz; remote = $o.remote })) $extra
        if ($r.Code -eq 0) { $failures += "T2 $($o.n): expected refusal" }
        if ($r.Out -notmatch 'overlap' -or $r.Out -notmatch [regex]::Escape($o.name)) { $failures += "T2 $($o.n): message must say overlap and name $($o.name): $($r.Out)" }
        if ((Get-MainStatus) -ne $before) { $failures += "T2 $($o.n): main status changed" }
        if ((Invoke-NasSsh "cd '$work' && ls docs 2>&1 | head -1") -match 'z.md') { $failures += "T2 $($o.n): scp leftover in main tree" }
        Test-NoWtLeft "T2 $($o.n)"
        Reset-Main
    }

    # T3 (AC5): push rejected once -> retry succeeds
    Invoke-NasSsh "touch '$bare/failonce'; cd '$work' && echo dirt > unrelated.txt" | Out-Null
    $before = Get-MainStatus
    $f3 = Write-Local 'n3.md' 'n3'
    $r = Invoke-Sua (New-Map @(@{ local = $f3; remote = 'docs/n3.md' })) @('-Force', '-TempWorktree')
    if ($r.Code -ne 0) { $failures += "T3 expected success after one retry, code=$($r.Code): $($r.Out)" }
    if ((Get-BareFile 'docs/n3.md') -ne 'n3') { $failures += 'T3 bare repo missing docs/n3.md' }
    if ((Get-MainStatus) -ne $before) { $failures += 'T3 main status changed' }
    Test-NoWtLeft 'T3'

    # T4 (AC5 AC4): push always rejected -> throws, cleaned up
    Invoke-NasSsh "touch '$bare/failalways'" | Out-Null
    $before = Get-MainStatus
    $f4 = Write-Local 'n4.md' 'n4'
    $r = Invoke-Sua (New-Map @(@{ local = $f4; remote = 'docs/n4.md' })) @('-Force', '-TempWorktree')
    if ($r.Code -eq 0) { $failures += 'T4 expected failure (not a warning) when push always rejected' }
    if ((Get-BareFile 'docs/n4.md') -match '^n4$') { $failures += 'T4 docs/n4.md must not be on bare' }
    if ((Get-MainStatus) -ne $before) { $failures += 'T4 main status changed' }
    if ((Invoke-NasSsh "cd '$work' && ls docs 2>&1") -match 'n4.md') { $failures += 'T4 scp leftover in main tree' }
    Test-NoWtLeft 'T4'
    Invoke-NasSsh "rm -f '$bare/failalways'" | Out-Null
    Reset-Main

    # T9 (AC4): mkdir/scp mid-batch failure -> no leftovers in main tree
    Invoke-NasSsh "cd '$work' && echo dirt > unrelated.txt" | Out-Null
    $before = Get-MainStatus
    $fa = Write-Local 'first.md' 'first'; $fb = Write-Local 'second.md' 'second'
    $r = Invoke-Sua (New-Map @(@{ local = $fa; remote = 'docs/first.md' }, @{ local = $fb; remote = 'blocker.txt/second.md' })) @('-Force', '-TempWorktree')
    if ($r.Code -eq 0) { $failures += 'T9 expected failure on mid-batch error' }
    if ((Get-MainStatus) -ne $before) { $failures += 'T9 main status changed' }
    if ((Invoke-NasSsh "cd '$work' && ls docs 2>&1") -match 'first.md') { $failures += 'T9 scp leftover in main tree' }
    Test-NoWtLeft 'T9'
    Reset-Main

    # T6 (AC9): same file twice WITHOUT -Force; baseline compares against the worktree (origin) content
    Invoke-NasSsh "cd '$work' && echo dirt > unrelated.txt" | Out-Null
    $fv = Write-Local 'v.md' 'v1'
    $r = Invoke-Sua (New-Map @(@{ local = $fv; remote = 'docs/v.md' })) @('-TempWorktree')
    if ($r.Code -ne 0) { $failures += "T6 first publish failed: $($r.Out)" }
    [IO.File]::WriteAllText($fv, 'v2', [Text.UTF8Encoding]::new($false))
    $before = Get-MainStatus
    # v2.22.0: docs/v.md now exists upstream, so the second upload must declare the commit it was edited from (the upstream tip it just re-read).
    $tipV = Invoke-NasSsh "git --git-dir='$bare' rev-parse master"
    $r = Invoke-Sua (New-Map @(@{ local = $fv; remote = 'docs/v.md' })) @('-TempWorktree', '-BaseCommit', $tipV)
    if ($r.Code -ne 0) { $failures += "T6 second publish must not be judged a conflict: $($r.Out)" }
    if ((Get-BareFile 'docs/v.md') -ne 'v2') { $failures += 'T6 bare repo should hold v2' }
    if ((Get-MainStatus) -ne $before) { $failures += 'T6 main status changed' }
    Test-NoWtLeft 'T6'

    # T7: the lock uses the MAIN RemoteRoot and the taxonomy engine is gone (static check)
    $src = Get-Content -LiteralPath $scriptPath -Raw
    if ($src -notmatch 'temp-worktree-fallback') { $failures += 'T7 capabilities lacks temp-worktree-fallback' }
    if ($src -notmatch '-LockRoot \$RemoteRoot') { $failures += 'T7 Invoke-PublishCore must receive -LockRoot <main root>' }
    if (($src -split "`n" | Where-Object { $_ -notmatch '^\s*#' }) -match 'Assert-TaxonomyAllowsWrite') { $failures += 'T7 the retired taxonomy engine must not come back (v2.24.0)' }
} finally {
    Invoke-NasSsh "cd '$work' && git worktree prune; for g in /tmp/sgb-wt-*/.git; do grep -q '$testRoot/' `$g 2>/dev/null && rm -rf `$(dirname `$g); done; rm -rf '$testRoot'" | Out-Null
    Remove-Item -Recurse -Force $localDir -ErrorAction SilentlyContinue
}
if ($failures.Count -gt 0) { $failures | ForEach-Object { Write-Host "[FAIL] $_" }; exit 1 }
Write-Host '[PASS] publish-temp-worktree'; exit 0
