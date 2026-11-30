# stash-actions.tests.ps1
# Mode: Offline
# SPEC-8.1  offline, no network: the three stash actions through the shared fixture (dry-run of stash-drop: dryrun-contract.tests.ps1)
# stash-list / stash-show (read-only) and stash-drop (protected) of synology-git-backend v2.36.0.
# Scenarios: same as work tree, same as upstream only, differs on both sides, deletion (file gone / file still there),
# untracked file (stash^3), a stash with no change at all (all_present false). Drop only when all_present, by sha, and the
# index shift after earlier drops must not drop the wrong stash. ASCII only. Exit: 0 pass, 1 fail.
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'fixtures\offline-fixture.ps1')
$dir = Split-Path $PSScriptRoot -Parent
$backend = Join-Path $dir 'synology-git-backend.ps1'
$u8 = [Text.UTF8Encoding]::new($false)
$script:fail = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') { if ($ok) { Write-Host "PASS $name" } else { Write-Host "FAIL $name $detail"; $script:fail++ } }
function G([string]$d, [string[]]$a) { $p = $ErrorActionPreference; $ErrorActionPreference = 'Continue'; try { (& git -C $d @a 2>&1 | ForEach-Object { "$_" }) -join "`n" } finally { $ErrorActionPreference = $p } }
function LastJson($r) { $l = @($r.Output | Where-Object { "$_".Trim() -ne '' }) | Select-Object -Last 1; try { "$l" | ConvertFrom-Json } catch { $null } }
function Run($fx, [string]$act, [string[]]$a = @()) { Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action $act -BackendArgs $a }

# ---- static assertions (AC1, AC7) ----
$src = [IO.File]::ReadAllText($backend)
$vs = [regex]::Match($src, "ValidateSet\(([^)]*)\)").Groups[1].Value
foreach ($n in 'stash-list', 'stash-show', 'stash-drop') { Check "ValidateSet has $n" ($vs -match "'$n'") }
$m = [regex]::Match($src, '\$mutatingActions\s*=\s*@\(([^)]*)\)')
$mut = @([regex]::Matches($m.Groups[1].Value, "'([a-z-]+)'") | ForEach-Object { $_.Groups[1].Value })
Check 'mutatingActions has stash-drop' ($mut -contains 'stash-drop')
Check 'mutatingActions has no stash-list / stash-show' (($mut -notcontains 'stash-list') -and ($mut -notcontains 'stash-show'))
$d = & powershell -NoProfile -ExecutionPolicy Bypass -File $backend -Action describe 2>&1 | ForEach-Object { "$_" }
$dj = $null; try { $dj = ($d | Select-Object -Last 1) | ConvertFrom-Json } catch { }
Check 'describe is JSON' ($null -ne $dj)
if ($dj) {
    foreach ($n in 'stash-list', 'stash-show', 'stash-drop') { Check "describe capabilities has $n" (@($dj.capabilities) -contains $n) }
    Check 'describe version is 2.36.0' ($dj.version -match '^2\.(3[6-9]|[4-9][0-9])\.[0-9]+$') "version=$($dj.version)"
}
Check 'header version v2.36.0' ($src -match '2\.(3[6-9]|[4-9][0-9])\.[0-9]+')
Check 'git-queue-sheet SgbQVersion 2.36.0' ([IO.File]::ReadAllText((Join-Path $dir 'git-queue-sheet.ps1')) -match "SgbQVersion\s*=\s*'2\.(3[6-9]|[4-9][0-9])\.[0-9]+'")
Check 'SKILL.md frontmatter version 2.36.0' ([IO.File]::ReadAllText((Join-Path $dir 'SKILL.md')) -match '(?s)^---.*?2\.(3[6-9]|[4-9][0-9])\.[0-9]+.*?---')
Check 'README.md has 2.36.0' ([IO.File]::ReadAllText((Join-Path $dir 'README.md')) -match '2\.(3[6-9]|[4-9][0-9])\.[0-9]+')

# ---- fixture ----
$seed = @{ 'README.md' = "seed`n"; 'f1.txt' = "s1`n"; 'f2.txt' = "s2`n"; 'f3.txt' = "s3`n"; 'f4.txt' = "s4`n"; 'f5.txt' = "s5`n" }
$fx = New-OfflineFixture -SeedFiles $seed -Name 'stash'
function W([string]$root, [string]$p, [string]$c) { [IO.File]::WriteAllText((Join-Path $root $p), $c, $u8) }
try {
    $nas = $fx.Nas
    # stashes (oldest first); every stash restores the tree to HEAD
    W $nas 'f1.txt' "w1`n";            G $nas @('stash', 'push', '-q', '-m', 'S_wt') | Out-Null
    W $nas 'f2.txt' "u2`n";            G $nas @('stash', 'push', '-q', '-m', 'S_up') | Out-Null
    W $nas 'f3.txt' "d3`n";            G $nas @('stash', 'push', '-q', '-m', 'S_diff') | Out-Null
    Remove-Item -LiteralPath (Join-Path $nas 'f4.txt');   G $nas @('stash', 'push', '-q', '-m', 'S_delgone') | Out-Null
    Remove-Item -LiteralPath (Join-Path $nas 'f5.txt');   G $nas @('stash', 'push', '-q', '-m', 'S_delstill') | Out-Null
    W $nas 'n6.txt' "n6`n";            G $nas @('stash', 'push', '-q', '-u', '-m', 'S_untracked') | Out-Null
    $head = G $nas @('rev-parse', 'HEAD')
    $idxCommit = G $nas @('commit-tree', 'HEAD^{tree}', '-m', 'index')
    $emptySha = G $nas @('commit-tree', 'HEAD^{tree}', '-p', $head, '-p', $idxCommit, '-m', 'On master: S_empty')
    G $nas @('stash', 'store', '-m', 'S_empty', $emptySha) | Out-Null
    # upstream gets f2 = u2 (via the clone); the NAS tree does not pull it
    W $fx.Clone 'f2.txt' "u2`n"; G $fx.Clone @('add', 'f2.txt') | Out-Null; G $fx.Clone @('commit', '-q', '-m', 'up f2') | Out-Null; G $fx.Clone @('push', '-q', 'origin', 'master') | Out-Null
    # work tree end state: f1 = w1 (same as S_wt), f4 gone (S_delgone), n6 = n6 (S_untracked); f3, f5 stay as HEAD
    W $nas 'f1.txt' "w1`n"; Remove-Item -LiteralPath (Join-Path $nas 'f4.txt'); W $nas 'n6.txt' "n6`n"

    $shaOf = @{}
    foreach ($ln in (G $nas @('stash', 'list', '--format=%H %s')) -split "`n") { $p = $ln -split ' ', 2; $shaOf[($p[1] -replace '^On master: ', '')] = $p[0] }
    Check 'fixture has 7 stashes' ($shaOf.Count -eq 7) ($shaOf.Keys -join ',')
    function ListShas { @((G $nas @('stash', 'list', '--format=%H')) -split "`n" | Where-Object { $_ }) }
    function Snap { (G $nas @('stash', 'list', '--format=%gd %H')) + "`n" + (G $nas @('status', '--porcelain=v1', '-uall')) + "`n" + (G $nas @('rev-parse', 'HEAD')) }

    # ---- stash-list (AC2) ----
    $before = Snap; $logN = @(Get-FixtureStubCalls $fx).Count
    $r = Run $fx 'stash-list'
    $after = Snap
    $calls = @(Get-FixtureStubCalls $fx | Select-Object -Skip $logN)
    $j = LastJson $r
    Check 'stash-list exit 0' ($r.ExitCode -eq 0) ($r.Output -join ' | ')
    Check 'stash-list lists 7 with index/name/sha/subject' ($j -and @($j.stashes).Count -eq 7 -and $j.stashes[0].index -eq 0 -and $j.stashes[0].name -eq 'stash@{0}' -and $j.stashes[0].sha -match '^[0-9a-f]{40}$' -and "$($j.stashes[0].subject)" -match 'S_empty') ($r.Output -join ' | ')
    Check 'stash-list shas match git' ($j -and ((@($j.stashes | ForEach-Object { $_.sha }) -join ',') -eq ((ListShas) -join ',')))
    Check 'stash-list leaves stashes, tree and HEAD unchanged' ($before -eq $after)
    Check 'stash-list takes no remote lock' (@($calls | Where-Object { $_ -match 'mkdir' }).Count -eq 0)

    # ---- stash-show (AC3) ----
    function Show([string]$ref) { $rr = Run $fx 'stash-show' @('-Ref', $ref); [pscustomobject]@{ R = $rr; J = (LastJson $rr) } }
    function File($s, [string]$p) { @($s.J.files | Where-Object { $_.path -eq $p })[0] }
    $before = Snap
    $s = Show $shaOf['S_wt']
    Check 'S_wt: present via work tree' ($s.J -and $s.J.all_present -eq $true -and (File $s 'f1.txt').change -eq 'M' -and (File $s 'f1.txt').same_in_worktree -eq $true -and (File $s 'f1.txt').same_in_upstream -eq $false -and (File $s 'f1.txt').present -eq $true) ($s.R.Output -join ' | ')
    $s = Show $shaOf['S_up']
    Check 'S_up: present via upstream only' ($s.J -and $s.J.all_present -eq $true -and (File $s 'f2.txt').same_in_worktree -eq $false -and (File $s 'f2.txt').same_in_upstream -eq $true) ($s.R.Output -join ' | ')
    $s = Show $shaOf['S_diff']
    Check 'S_diff: differs on both sides' ($s.J -and $s.J.all_present -eq $false -and (File $s 'f3.txt').present -eq $false -and (File $s 'f3.txt').same_in_worktree -eq $false -and (File $s 'f3.txt').same_in_upstream -eq $false) ($s.R.Output -join ' | ')
    $s = Show $shaOf['S_delgone']
    Check 'S_delgone: deletion, file gone from work tree' ($s.J -and $s.J.all_present -eq $true -and (File $s 'f4.txt').change -eq 'D' -and (File $s 'f4.txt').present -eq $true) ($s.R.Output -join ' | ')
    $s = Show $shaOf['S_delstill']
    Check 'S_delstill: deletion, file still in work tree and upstream' ($s.J -and $s.J.all_present -eq $false -and (File $s 'f5.txt').change -eq 'D' -and (File $s 'f5.txt').present -eq $false) ($s.R.Output -join ' | ')
    $s = Show $shaOf['S_untracked']
    Check 'S_untracked: stash^3 file seen as A and present' ($s.J -and $s.J.all_present -eq $true -and (File $s 'n6.txt').change -eq 'A' -and (File $s 'n6.txt').present -eq $true) ($s.R.Output -join ' | ')
    $s = Show $shaOf['S_empty']
    Check 'S_empty: no change at all -> all_present false, zero files' ($s.J -and $s.J.all_present -eq $false -and @($s.J.files).Count -eq 0) ($s.R.Output -join ' | ')
    $s = Show 'stash@{0}'
    Check 'stash-show accepts stash@{N}' ($s.J -and $s.J.sha -eq $shaOf['S_empty'])
    $s = Show ('0' * 40)
    Check 'stash-show unknown sha: non-zero exit' ($s.R.ExitCode -ne 0)
    Check 'stash-show leaves stashes, tree and HEAD unchanged' ($before -eq (Snap))

    # ---- stash-drop refusals (AC5) ----
    $refuse = [ordered]@{
        'differing file (S_diff)' = @('-Ref', $shaOf['S_diff'])
        'deletion with file still there (S_delstill)' = @('-Ref', $shaOf['S_delstill'])
        'no change (S_empty)' = @('-Ref', $shaOf['S_empty'])
        'missing -Ref' = @()
        'short sha' = @('-Ref', $shaOf['S_wt'].Substring(0, 10))
        'stash@{N} name' = @('-Ref', 'stash@{5}')
        'sha not in the stash list' = @('-Ref', ('1' * 40))
    }
    foreach ($k in $refuse.Keys) {
        $b = Snap; $r = Run $fx 'stash-drop' @($refuse[$k]); $j = LastJson $r
        Check "stash-drop refuses: $k" (($r.ExitCode -ne 0) -and $j -and $j.status -eq 'BLOCKED' -and $b -eq (Snap)) ($r.Output -join ' | ')
    }

    # ---- stash-drop success + index shift (AC4) ----
    $order = 'S_wt', 'S_up', 'S_delgone', 'S_untracked'
    foreach ($k in $order) {
        $sha = $shaOf[$k]; $listBefore = ListShas
        $r = Run $fx 'stash-drop' @('-Ref', $sha); $j = LastJson $r
        $listAfter = ListShas
        $expect = @($listBefore | Where-Object { $_ -ne $sha })
        Check "stash-drop $k : COMPLETED, only that sha gone" (($r.ExitCode -eq 0) -and $j -and $j.status -eq 'COMPLETED' -and (($listAfter -join ',') -eq ($expect -join ',')) -and (@($j.side_effects | Where-Object { "$_" -like "*$sha*" }).Count -ge 1)) ($r.Output -join ' | ')
    }
    $rest = ListShas
    Check 'remaining stashes are S_diff, S_delstill, S_empty' ((($rest | Sort-Object) -join ',') -eq ((@($shaOf['S_diff'], $shaOf['S_delstill'], $shaOf['S_empty']) | Sort-Object) -join ','))
    $r = Run $fx 'stash-drop' @('-Ref', $shaOf['S_wt']); $j = LastJson $r
    Check 'stash-drop of an already-dropped sha is refused (BLOCKED)' (($r.ExitCode -ne 0) -and $j -and $j.status -eq 'BLOCKED')
} finally { Remove-OfflineFixture $fx }

# ---- stash-list with no stash at all (AC2: empty list, exit 0) ----
$fx0 = New-OfflineFixture -SeedFiles $seed -Name 'stash-none'
try {
    $r0 = Run $fx0 'stash-list'; $j0 = LastJson $r0
    Check 'stash-list with no stash: exit 0' ($r0.ExitCode -eq 0) ($r0.Output -join ' | ')
    Check 'stash-list with no stash: empty stashes list' ($j0 -and (@($j0.stashes).Count -eq 0)) ($r0.Output -join ' | ')
} finally { Remove-OfflineFixture $fx0 }
if ($script:fail -gt 0) { Write-Host "FAILED: $($script:fail)"; exit 1 }
Write-Host 'PASS'; exit 0
