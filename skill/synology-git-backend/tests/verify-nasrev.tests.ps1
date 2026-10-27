# verify-nasrev.tests.ps1
# Mode: Offline
# SPEC-8.5  second hop: verify-published judges "published" by `git merge-base --is-ancestor <commit> <upstream tip>`, so an upstream that
#           moved on, a NAS tree on another branch and a -TempWorktree detached push are all still OK, and an unpublished commit never is
# SPEC-8.8  result / error consistency: nas-rev-sync is read-only for real (refs, HEAD and FETCH_HEAD of the NAS tree unchanged), and an
#           unreachable upstream is an error, never invented "0 ahead / 0 behind"
# Contract AC9 (verify-published = ancestor check) and AC10 (nas-rev-sync leaves refs and FETCH_HEAD unchanged).
# All repos are temp dirs built by the shared offline fixture; ssh/scp are the fixture stubs. No NAS, no network.
#   V1  publish from the NAS tree, then upstream advances            -> verify-published -Commit <sha> OK (exit 0); tip != NAS HEAD
#   V2  same, NAS main tree switched to another branch               -> OK with -BranchName master; no -BranchName fails closed (not OK)
#   V3  sync-upload-ahead -TempWorktree detached push                -> OK for the pushed sha while the NAS main tree lags upstream
#   V4  unpublished: a NAS-only commit, an unknown sha, a commit only on another upstream branch -> FAILED (exit 1), never OK
#   V5  source: the verify-published case block itself runs merge-base --is-ancestor (code, not a comment)
#   N1  nas-rev-sync with NAS in sync / ahead / upstream advanced    -> correct counts; for-each-ref, HEAD and FETCH_HEAD (bytes + mtime) unchanged
#   N2  a FETCH_HEAD that already exists is left untouched
#   N3  upstream unreachable (ls-remote fails)                       -> non-zero exit, no counts JSON
#   N4  source: the nas-rev-sync case block runs no `git fetch`
#   N5  b6r: ssh delivers the remote command with its double quotes stripped (Windows PowerShell 5.1 native-argument rule; stub
#       SGB_STUB_STRIP_DQUOTES=1) and git ls-remote prints the REAL `<sha><TAB>refs/heads/<branch>` line (N9 proves the format):
#       head == upstream tip -> ahead 0 behind 0 counts_known true, upstream_sha exactly the 40-hex tip (no ref name glued on)
#   N6  same transport, NAS one commit ahead of the tip -> ahead 1 behind 0 counts_known true
#   N7  same transport, tip object truly unknown on the NAS -> counts_known false, ahead 0, behind 1, upstream_sha exactly the tip
#   N8  the nas-rev-sync remote command text carries no double quote (the stripped form would change its meaning)
# ASCII only. Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'fixtures\offline-fixture.ps1')
$backend = Join-Path (Split-Path $PSScriptRoot -Parent) 'synology-git-backend.ps1'
$u8 = [Text.UTF8Encoding]::new($false)
$script:fail = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') { if ($ok) { Write-Host "PASS $name" } else { Write-Host "FAIL $name $detail"; $script:fail++ } }
function Up([string]$d, [string[]]$a) { $p = $ErrorActionPreference; $ErrorActionPreference = 'Continue'; try { (& git -C $d @a 2>&1 | ForEach-Object { "$_" }) -join "`n" } finally { $ErrorActionPreference = $p } }
function Txt($r) { ($r.Output -join ' | ') }
function Sha([string]$d, [string]$ref) { (Up $d @('rev-parse', $ref)).Trim() }
function Get-Json($r) {
    $last = @($r.Output | Where-Object { "$_".Trim() -ne '' }) | Select-Object -Last 1
    try { return ("$last" | ConvertFrom-Json) } catch { return $null }
}
function Get-Snapshot([string]$nas) {
    # everything nas-rev-sync must not change: all refs, HEAD, and FETCH_HEAD (content hash + mtime, or absent)
    $fh = Join-Path $nas '.git\FETCH_HEAD'
    $f = if (Test-Path -LiteralPath $fh) { $i = Get-Item -LiteralPath $fh; "FETCH_HEAD size=$($i.Length) mtime=$($i.LastWriteTimeUtc.Ticks) sha=$((Get-FileHash -LiteralPath $fh -Algorithm SHA256).Hash)" } else { 'FETCH_HEAD absent' }
    return ((Up $nas @('for-each-ref')) + "`nHEAD=" + (Sha $nas 'HEAD') + "`nbranch=" + (Up $nas @('symbolic-ref', '-q', 'HEAD')) + "`n" + $f)
}
function Push-Upstream([object]$fx, [string]$file, [string]$text, [string]$branch = 'master') {
    # the caller's clone commits one file and pushes it to the upstream (simulates another machine moving upstream on)
    Up $fx.Clone @('fetch', '-q', 'origin') | Out-Null
    $baseRef = if ((Up $fx.Clone @('rev-parse', '--verify', '-q', "origin/$branch")) -match '^[0-9a-f]{40}$') { "origin/$branch" } else { 'origin/master' }
    Up $fx.Clone @('checkout', '-q', '-B', $branch, $baseRef) | Out-Null
    [IO.File]::WriteAllText((Join-Path $fx.Clone $file), $text, $u8)
    Up $fx.Clone @('add', $file) | Out-Null; Up $fx.Clone @('commit', '-q', '-m', "peer $file") | Out-Null
    Up $fx.Clone @('push', '-q', 'origin', $branch) | Out-Null
    $h = Sha $fx.Clone 'HEAD'
    Check "setup: peer push of $file reached upstream $branch" ((Sha $fx.Upstream $branch) -eq $h) "upstream=$(Sha $fx.Upstream $branch) peer=$h"
    return $h
}
$bs = [IO.File]::ReadAllText($backend, $u8)
$lines = $bs -split "`r?`n"
function Get-CaseCode([string]$name) {
    $start = -1
    for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match "^\s{4}'$([regex]::Escape($name))'\s*\{") { $start = $i; break } }
    if ($start -lt 0) { return $null }
    $end = $lines.Count - 1
    for ($j = $start + 1; $j -lt $lines.Count; $j++) { if ($lines[$j] -match "^\s{4}'[a-z-]+'\s*\{" -or $lines[$j] -match '^\}') { $end = $j - 1; break } }
    return ((@($lines[$start..$end]) | Where-Object { -not $_.TrimStart().StartsWith('#') }) -join "`n")
}

# ---- V5 / N4: source (comment-stripped) ----
$vpCode = Get-CaseCode 'verify-published'
Check 'V5 verify-published case block runs merge-base --is-ancestor' ($null -ne $vpCode -and $vpCode -match 'merge-base\s+--is-ancestor')
Check 'V5 verify-published does not decide by HEAD == tip equality' ($null -ne $vpCode -and $vpCode -notmatch '\$\w*[Hh]ead\w*\s+-eq\s+\$\w*[Tt]ip')
$nrCode = Get-CaseCode 'nas-rev-sync'
Check 'N4 nas-rev-sync case block has no git fetch' ($null -ne $nrCode -and $nrCode -notmatch 'git\s+fetch')
Check 'N4 nas-rev-sync reads the upstream tip with ls-remote' ($null -ne $nrCode -and $nrCode -match 'ls-remote')

$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n"; 'keep.txt' = "keep`n" }
$tmpd = Join-Path $fx.Root 'local'; New-Item -ItemType Directory -Path $tmpd | Out-Null
try {
    # ---- V1: publish from the NAS tree, then upstream advances ----
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'a.txt'), "A`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'a.txt', '-Message', 'add a')
    $pub = Sha $fx.Nas 'HEAD'
    Check 'V1 setup: publish COMPLETED and upstream has the commit' (($r.ExitCode -eq 0) -and ((Sha $fx.Upstream 'master') -eq $pub)) "exit=$($r.ExitCode) $(Txt $r)"
    $peer = Push-Upstream $fx 'peer1.txt' "p1`n"
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action verify-published -BackendArgs @('-BranchName', 'master', '-Commit', $pub)
    Check 'V1 upstream moved on (tip != published sha, tip != NAS HEAD): still OK, exit 0' (($peer -ne $pub) -and ($r.ExitCode -eq 0) -and (($r.Output -join "`n") -match 'OK verify-published')) "exit=$($r.ExitCode) $(Txt $r)"
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action verify-published -BackendArgs @('-BranchName', 'master')
    Check 'V1 default commit (NAS HEAD, an ancestor of the advanced tip): OK, exit 0' (($r.ExitCode -eq 0) -and (($r.Output -join "`n") -match 'OK verify-published')) "exit=$($r.ExitCode) $(Txt $r)"

    # ---- V2: the NAS main tree is on another branch ----
    Up $fx.Nas @('checkout', '-q', '-b', 'side') | Out-Null
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action verify-published -BackendArgs @('-BranchName', 'master', '-Commit', $pub)
    Check 'V2 NAS on branch side, -BranchName master: OK, exit 0' (($r.ExitCode -eq 0) -and (($r.Output -join "`n") -match 'OK verify-published')) "exit=$($r.ExitCode) $(Txt $r)"
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action verify-published -BackendArgs @('-Commit', $pub)
    Check 'V2 NAS on branch side, no -BranchName (upstream has no branch side): fails closed, never OK' (($r.ExitCode -ne 0) -and (($r.Output -join "`n") -notmatch 'OK verify-published')) "exit=$($r.ExitCode) $(Txt $r)"
    Up $fx.Nas @('checkout', '-q', 'master') | Out-Null

    # ---- V3: sync-upload-ahead -TempWorktree detached push; the NAS main tree stays behind ----
    Up $fx.Nas @('pull', '-q', '--ff-only', 'origin', 'master') | Out-Null
    $f = Join-Path $tmpd 'tw.txt'; [IO.File]::WriteAllText($f, "tw`n", $u8)
    $map = Join-Path $tmpd 'map.json'; [IO.File]::WriteAllText($map, (ConvertTo-Json -InputObject @(@{ local = $f; remote = 'tw.txt' }) -Compress), $u8)
    $nasBefore = Sha $fx.Nas 'HEAD'
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action sync-upload-ahead -BackendArgs @('-FileMapFile', $map, '-Message', 'temp worktree add', '-TempWorktree')
    $twSha = Sha $fx.Upstream 'master'
    Check 'V3 setup: temp-worktree push landed on upstream, NAS main tree HEAD did not move' (($r.ExitCode -eq 0) -and ($twSha -ne $nasBefore) -and ((Sha $fx.Nas 'HEAD') -eq $nasBefore)) "exit=$($r.ExitCode) $(Txt $r)"
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action verify-published -BackendArgs @('-BranchName', 'master', '-Commit', $twSha)
    Check 'V3 the detached-pushed sha: OK, exit 0 (the main tree lags upstream, which does not decide the result)' (($r.ExitCode -eq 0) -and (($r.Output -join "`n") -match 'OK verify-published')) "exit=$($r.ExitCode) $(Txt $r)"

    # ---- V4: never OK when the commit is not in the upstream branch ----
    Up $fx.Nas @('pull', '-q', '--ff-only', 'origin', 'master') | Out-Null
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'local-only.txt'), "L`n", $u8)
    Up $fx.Nas @('add', 'local-only.txt') | Out-Null; Up $fx.Nas @('commit', '-q', '-m', 'nas-only commit') | Out-Null
    $localOnly = Sha $fx.Nas 'HEAD'
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action verify-published -BackendArgs @('-BranchName', 'master')
    Check 'V4 NAS-only commit (HEAD ahead of upstream): FAILED, exit 1, "NOT PUSHED TO UPSTREAM"' (($r.ExitCode -eq 1) -and (($r.Output -join "`n") -match 'NOT PUSHED TO UPSTREAM') -and (($r.Output -join "`n") -notmatch 'OK verify-published')) "exit=$($r.ExitCode) $(Txt $r)"
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action verify-published -BackendArgs @('-BranchName', 'master', '-Commit', $localOnly)
    Check 'V4 explicit -Commit of the NAS-only commit: FAILED, exit 1' (($r.ExitCode -eq 1) -and (($r.Output -join "`n") -notmatch 'OK verify-published')) "exit=$($r.ExitCode) $(Txt $r)"
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action verify-published -BackendArgs @('-BranchName', 'master', '-Commit', ('0123456789abcdef0123456789abcdef01234567'))
    Check 'V4 unknown sha: FAILED, exit 1' (($r.ExitCode -eq 1) -and (($r.Output -join "`n") -notmatch 'OK verify-published')) "exit=$($r.ExitCode) $(Txt $r)"
    Up $fx.Nas @('reset', '-q', '--hard', 'HEAD~1') | Out-Null
    $other = Push-Upstream $fx 'only-on-other.txt' "o`n" 'other'
    Up $fx.Nas @('fetch', '-q', 'origin', 'other') | Out-Null
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action verify-published -BackendArgs @('-BranchName', 'master', '-Commit', $other)
    Check 'V4 a commit that exists only on another upstream branch is not "published" to master: FAILED, exit 1' (($r.ExitCode -eq 1) -and (($r.Output -join "`n") -notmatch 'OK verify-published')) "exit=$($r.ExitCode) $(Txt $r)"
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action verify-published -BackendArgs @('-BranchName', 'other', '-Commit', $other)
    Check 'V4 control: the same commit against branch other: OK' (($r.ExitCode -eq 0) -and (($r.Output -join "`n") -match 'OK verify-published')) "exit=$($r.ExitCode) $(Txt $r)"
    Up $fx.Clone @('checkout', '-q', 'master') | Out-Null

    # ---- N1: nas-rev-sync leaves refs / HEAD / FETCH_HEAD unchanged and reports correct counts ----
    Up $fx.Nas @('checkout', '-q', 'master') | Out-Null
    Up $fx.Nas @('pull', '-q', '--ff-only', 'origin', 'master') | Out-Null
    $snap = Get-Snapshot $fx.Nas
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action nas-rev-sync -BackendArgs @('-BranchName', 'master')
    $j = Get-Json $r
    Check 'N1 in sync: exit 0, ahead 0 behind 0, not dirty, head_sha = NAS HEAD' (($r.ExitCode -eq 0) -and $null -ne $j -and $j.ahead -eq 0 -and $j.behind -eq 0 -and $j.dirty -eq $false -and $j.head_sha -eq (Sha $fx.Nas 'HEAD')) "exit=$($r.ExitCode) $(Txt $r)"
    Check 'N1 in sync: counts_known true and upstream_sha is exactly the 40-hex tip' ($null -ne $j -and $j.counts_known -eq $true -and $j.upstream_sha -eq (Sha $fx.Upstream 'master')) "[$($j.upstream_sha)]"
    Check 'N1 in sync: refs, HEAD and FETCH_HEAD unchanged' ((Get-Snapshot $fx.Nas) -eq $snap) "before=[$snap] after=[$(Get-Snapshot $fx.Nas)]"

    [IO.File]::WriteAllText((Join-Path $fx.Nas 'n1.txt'), "n1`n", $u8)
    Up $fx.Nas @('add', 'n1.txt') | Out-Null; Up $fx.Nas @('commit', '-q', '-m', 'nas ahead') | Out-Null
    $snap = Get-Snapshot $fx.Nas
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action nas-rev-sync -BackendArgs @('-BranchName', 'master')
    $j = Get-Json $r
    Check 'N1 NAS one commit ahead: ahead 1 behind 0' (($r.ExitCode -eq 0) -and $null -ne $j -and $j.ahead -eq 1 -and $j.behind -eq 0) "exit=$($r.ExitCode) $(Txt $r)"
    Check 'N1 NAS ahead: refs, HEAD and FETCH_HEAD unchanged' ((Get-Snapshot $fx.Nas) -eq $snap) "before=[$snap] after=[$(Get-Snapshot $fx.Nas)]"
    Up $fx.Nas @('push', '-q', 'origin', 'master') | Out-Null

    Up $fx.Clone @('pull', '-q', '--ff-only', 'origin', 'master') | Out-Null
    $peer2 = Push-Upstream $fx 'peer2.txt' "p2`n"
    $snap = Get-Snapshot $fx.Nas
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action nas-rev-sync -BackendArgs @('-BranchName', 'master')
    $j = Get-Json $r
    Check 'N1 upstream advanced (new objects not on the NAS yet): behind >= 1, ahead 0, exit 0' (($r.ExitCode -eq 0) -and $null -ne $j -and $j.behind -ge 1 -and $j.ahead -eq 0) "exit=$($r.ExitCode) $(Txt $r)"
    Check 'N1 upstream advanced: refs (incl. refs/remotes/origin/master), HEAD and FETCH_HEAD unchanged' ((Get-Snapshot $fx.Nas) -eq $snap) "before=[$snap] after=[$(Get-Snapshot $fx.Nas)]"
    Check 'N1 upstream advanced: the new upstream commit is still not an object of the NAS repo (nothing was fetched)' ((Up $fx.Nas @('cat-file', '-t', $peer2)) -notmatch '^commit') (Up $fx.Nas @('cat-file', '-t', $peer2))

    # ---- N2: an existing FETCH_HEAD is left alone ----
    Up $fx.Nas @('fetch', '-q', 'origin', 'other') | Out-Null
    $fhBefore = [IO.File]::ReadAllText((Join-Path $fx.Nas '.git\FETCH_HEAD'))
    Start-Sleep -Milliseconds 1200
    $snap = Get-Snapshot $fx.Nas
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action nas-rev-sync -BackendArgs @('-BranchName', 'master')
    Check 'N2 existing FETCH_HEAD (from a fetch of branch other): bytes and mtime unchanged' (($r.ExitCode -eq 0) -and ((Get-Snapshot $fx.Nas) -eq $snap) -and ([IO.File]::ReadAllText((Join-Path $fx.Nas '.git\FETCH_HEAD')) -eq $fhBefore)) "exit=$($r.ExitCode) before=[$snap] after=[$(Get-Snapshot $fx.Nas)]"

    # ---- N3: upstream unreachable ----
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action nas-rev-sync -BackendArgs @('-BranchName', 'master') -Env @{ SGB_STUB_FAIL_MATCH = 'ls-remote' }
    $j = Get-Json $r
    Check 'N3 ls-remote fails: non-zero exit and no counts JSON (not "0 ahead 0 behind")' (($r.ExitCode -ne 0) -and ($null -eq $j -or $null -eq $j.ahead)) "exit=$($r.ExitCode) $(Txt $r)"
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action nas-rev-sync -BackendArgs @('-BranchName', 'no-such-branch')
    $j = Get-Json $r
    Check 'N3 upstream has no such branch: non-zero exit and no counts JSON' (($r.ExitCode -ne 0) -and ($null -eq $j -or $null -eq $j.ahead)) "exit=$($r.ExitCode) $(Txt $r)"

    # ---- N5..N9 (b6r): real ssh transport (double quotes stripped) + real ls-remote line `<sha><TAB>refs/heads/master` ----
    $strip = @{ SGB_STUB_STRIP_DQUOTES = '1' }
    $hex40 = '^[0-9a-f]{40}$'
    Up $fx.Nas @('checkout', '-q', 'master') | Out-Null
    Up $fx.Nas @('pull', '-q', '--ff-only', 'origin', 'master') | Out-Null
    $tip = Sha $fx.Upstream 'master'
    $lsr = (Up $fx.Nas @('ls-remote', 'origin', 'refs/heads/master')).TrimEnd("`r", "`n")
    Check 'N9 premise: ls-remote prints "<sha><TAB>refs/heads/master" (real format)' ($lsr -eq ($tip + "`trefs/heads/master")) "[$lsr]"
    $snap = Get-Snapshot $fx.Nas
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action nas-rev-sync -BackendArgs @('-BranchName', 'master') -Env $strip
    $j = Get-Json $r
    Check 'N5 head == upstream tip: ahead 0 behind 0 counts_known true' (($r.ExitCode -eq 0) -and $null -ne $j -and $j.ahead -eq 0 -and $j.behind -eq 0 -and $j.counts_known -eq $true) "exit=$($r.ExitCode) $(Txt $r)"
    Check 'N5 head == upstream tip: upstream_sha is exactly the 40-hex tip (no tab / ref name glued on) and equals head_sha' ($null -ne $j -and "$($j.upstream_sha)" -match $hex40 -and $j.upstream_sha -eq $tip -and $j.head_sha -eq $tip) "[$($j.upstream_sha)] tip=$tip"
    Check 'N5 refs, HEAD and FETCH_HEAD unchanged' ((Get-Snapshot $fx.Nas) -eq $snap) "before=[$snap] after=[$(Get-Snapshot $fx.Nas)]"

    [IO.File]::WriteAllText((Join-Path $fx.Nas 'n6.txt'), "n6`n", $u8)
    Up $fx.Nas @('add', 'n6.txt') | Out-Null; Up $fx.Nas @('commit', '-q', '-m', 'nas ahead n6') | Out-Null
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action nas-rev-sync -BackendArgs @('-BranchName', 'master') -Env $strip
    $j = Get-Json $r
    Check 'N6 NAS one ahead of the tip: ahead 1 behind 0 counts_known true, upstream_sha = tip' (($r.ExitCode -eq 0) -and $null -ne $j -and $j.ahead -eq 1 -and $j.behind -eq 0 -and $j.counts_known -eq $true -and $j.upstream_sha -eq $tip) "exit=$($r.ExitCode) $(Txt $r)"
    Up $fx.Nas @('reset', '-q', '--hard', 'HEAD~1') | Out-Null

    Up $fx.Clone @('pull', '-q', '--ff-only', 'origin', 'master') | Out-Null
    $peer3 = Push-Upstream $fx 'peer3.txt' "p3`n"
    $snap = Get-Snapshot $fx.Nas
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action nas-rev-sync -BackendArgs @('-BranchName', 'master') -Env $strip
    $j = Get-Json $r
    Check 'N7 tip object unknown on the NAS: counts_known false, ahead 0, behind 1, exit 0' (($r.ExitCode -eq 0) -and $null -ne $j -and $j.counts_known -eq $false -and $j.ahead -eq 0 -and $j.behind -eq 1) "exit=$($r.ExitCode) $(Txt $r)"
    Check 'N7 tip object unknown: upstream_sha is exactly the 40-hex tip (no ref name glued on)' ($null -ne $j -and $j.upstream_sha -eq $peer3 -and "$($j.upstream_sha)" -match $hex40) "[$($j.upstream_sha)] tip=$peer3"
    Check 'N7 refs, HEAD and FETCH_HEAD unchanged, the tip was not fetched' (((Get-Snapshot $fx.Nas) -eq $snap) -and ((Up $fx.Nas @('cat-file', '-t', $peer3)) -notmatch '^commit')) "before=[$snap] after=[$(Get-Snapshot $fx.Nas)]"
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action nas-rev-sync -BackendArgs @('-BranchName', 'master') -Env @{ SGB_STUB_STRIP_DQUOTES = '1'; SGB_STUB_FAIL_MATCH = 'ls-remote' }
    $j = Get-Json $r
    Check 'N7 ls-remote fails over the stripped transport: non-zero exit, no counts JSON' (($r.ExitCode -ne 0) -and ($null -eq $j -or $null -eq $j.ahead)) "exit=$($r.ExitCode) $(Txt $r)"

    # N8: the command text that went over ssh (logged before the stub strips anything)
    $logLines = @(Get-Content -LiteralPath $fx.Log | Where-Object { $_ -match 'DIRTY_START' })
    Check 'N8 nas-rev-sync ssh command was logged' ($logLines.Count -ge 1) "log=$($fx.Log)"
    Check 'N8 no double quote in the nas-rev-sync remote command (ssh.exe on PowerShell 5.1 strips it)' (@($logLines | Where-Object { $_ -match '"' }).Count -eq 0) (($logLines | Select-Object -First 1))
} finally {
    Remove-OfflineFixture $fx
}
if ($script:fail -gt 0) { Write-Host "verify-nasrev.tests: $($script:fail) FAIL"; exit 1 }
Write-Host 'verify-nasrev.tests: all PASS'
exit 0
