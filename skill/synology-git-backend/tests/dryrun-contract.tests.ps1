# dryrun-contract.tests.ps1
# Mode: Offline
# SPEC-5    -DryRun of every mutating action is a zero-side-effect rehearsal or BLOCKED (non-zero exit)
# SPEC-8.3  dry-run zero side effects: before/after state comparison per action
# SPEC-8.8  the dry-run answer is a standard result (last line JSON, 12 fields)
# For every member of the backend's $mutatingActions: run it with -DryRun through the shared offline fixture and compare
# the state before and after: NAS working tree files, index, HEAD, refs, worktrees, stash, .git top-level entries,
# upstream refs, the caller's clone (files, .basehash sidecars, refs incl. refs/sgb), the remote lock directory, and the
# ssh/scp stub log (no write-type remote command, no scp). Kind 'rehearsal' = exit 0, COMPLETED, code DRYRUN_OK, no side
# effects; kind 'blocked' = exit non-zero (2), BLOCKED, code DRYRUN_UNSUPPORTED. ASCII only.
# Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'fixtures\offline-fixture.ps1')
$backend = Join-Path (Split-Path $PSScriptRoot -Parent) 'synology-git-backend.ps1'
$u8 = [Text.UTF8Encoding]::new($false)
$script:fail = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') { if ($ok) { Write-Host "PASS $name" } else { Write-Host "FAIL $name $detail"; $script:fail++ } }
function RGit([string]$dir, [string[]]$a) { $p = $ErrorActionPreference; $ErrorActionPreference = 'Continue'; try { (& git -C $dir -c core.quotepath=false --no-optional-locks @a 2>&1 | ForEach-Object { "$_" }) -join "`n" } finally { $ErrorActionPreference = $p } }
function Get-FileState([string]$dir) {
    $rows = Get-ChildItem -LiteralPath $dir -Recurse -Force -File | Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' } | Sort-Object FullName |
        ForEach-Object { $_.FullName.Substring($dir.Length) + ' ' + (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA1).Hash }
    return ($rows -join "`n")
}
function Get-RepoState([string]$dir) {
    $idx = Join-Path $dir '.git\index'
    $idxHash = if (Test-Path -LiteralPath $idx) { (Get-FileHash -LiteralPath $idx -Algorithm SHA1).Hash } else { 'none' }
    $gitTop = (Get-ChildItem -LiteralPath (Join-Path $dir '.git') -Force -Name | Sort-Object) -join ','
    return @(
        "index=$idxHash", "gittop=$gitTop", "head=$(RGit $dir @('rev-parse', 'HEAD'))",
        "refs=$(RGit $dir @('for-each-ref'))", "worktrees=$(RGit $dir @('worktree', 'list'))", "stash=$(RGit $dir @('stash', 'list'))",
        "status=$(RGit $dir @('status', '--porcelain=v1', '--untracked-files=all'))", "files=$(Get-FileState $dir)"
    ) -join "`n--`n"
}
function Get-State($fx, [string]$lockDir) {
    @{
        Nas = (Get-RepoState $fx.Nas)
        Upstream = (RGit $fx.Upstream @('for-each-ref'))
        Clone = (Get-RepoState $fx.Clone)
        Lock = (Test-Path -LiteralPath $lockDir)
    }
}
function Get-Result($r) {
    $last = @($r.Output | Where-Object { "$_".Trim() -ne '' }) | Select-Object -Last 1
    try { return ("$last" | ConvertFrom-Json) } catch { return $null }
}
$fields = 'status', 'code', 'repo', 'branch', 'action', 'requested_paths', 'commit', 'published', 'verified', 'side_effects', 'requires_user_authorization', 'safe_next_action'
$writeRx = '(^|[\s;&|''"(])(rm|mkdir|mv|cp|touch|tee|ln)\s|git\s+(add|commit|push|mv|rm|merge|revert|rebase|fetch|pull|reset|checkout|update-ref|gc|clean)\b|git\s+stash\s+(push|save|pop|apply|drop|clear)|git\s+branch\s+-[dDmM]|git\s+worktree\s+(add|remove|prune)|\.sgb-lock'

# kind per action: rehearsal (real read-only probes) or blocked. Args are what a real call would pass.
$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n"; 'del.txt' = "gone`n" }
try {
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'a.txt'), "dirty`n", $u8)                   # pending change on the NAS tree
    [IO.File]::WriteAllText((Join-Path $fx.Clone 'a.txt'), "upload`n", $u8)
    [IO.File]::WriteAllText((Join-Path $fx.Clone 'a.txt.basehash'), "0000`n", $u8)         # a sidecar a write must not refresh
    $map = Join-Path $fx.Clone 'map.json'
    [IO.File]::WriteAllText($map, ('{"a.txt":"' + ((Join-Path $fx.Clone 'a.txt') -replace '\\', '/') + '"}'), $u8)
    Invoke-OfflineGit $fx.Nas branch side | Out-Null
    $localA = Join-Path $fx.Clone 'a.txt'
    $table = [ordered]@{
        'write'              = @('blocked',   @('-RemotePath', 'a.txt', '-LocalFile', $localA))
        'remove'             = @('rehearsal', @('-RemotePath', 'del.txt'))
        'move'               = @('rehearsal', @('-RemotePath', 'del.txt', '-To', 'moved.txt'))
        'publish'            = @('rehearsal', @('-Paths', 'a.txt', '-Message', 'dry'))
        'archive-plan'       = @('blocked',   @('-LocalFile', $localA))
        'revert-and-sync'    = @('rehearsal', @('-Count', '1'))
        'push-files'         = @('blocked',   @('-FileMapFile', $map))
        'delete-branch'      = @('blocked',   @('-BranchName', 'side'))
        'write-commit'       = @('blocked',   @('-RemotePath', 'a.txt', '-LocalFile', $localA, '-Message', 'dry'))
        'remove-commit'      = @('rehearsal', @('-RemotePath', 'del.txt', '-Message', 'dry'))
        'nas-commit-native'  = @('rehearsal', @('-BranchName', 'master', '-Message', 'dry', '-Paths', 'a.txt'))
        'sync-upload-ahead'  = @('blocked',   @('-FileMapFile', $map, '-Message', 'dry'))
        'rebase-continue'    = @('blocked',   @('-BranchName', 'master'))
        'merge-ff'           = @('blocked',   @('-BranchName', 'side'))
        'realign-main-tree'  = @('blocked',   @())
        'reclaim-uploads'    = @('blocked',   @('-FileMapFile', $map))
        'push-branch'        = @('blocked',   @('-BranchName', 'side'))
        'snapshot-backup'    = @('blocked',   @())
        'archive-branch'     = @('blocked',   @('-BranchName', 'side'))
        'bundle-branch'      = @('blocked',   @('-BranchName', 'side@0000000000000000000000000000000000000000'))
        'retire-branch'      = @('blocked',   @('-BranchName', 'side@0000000000000000000000000000000000000000'))
        'fetch-upstream-ref' = @('rehearsal', @('-LocalRepo', $fx.Clone, '-BranchName', 'master'))
        'sync-local-clone'   = @('blocked',   @('-LocalRepo', $fx.Clone, '-Commit', '0000000000000000000000000000000000000000'))
        'stash-drop'         = @('rehearsal', @('-Ref', '0000000000000000000000000000000000000000'))
        'delete-bundle'      = @('blocked',   @('-BundleName', 'x.bundle', '-ConfirmDelete'))
    }
    # the table must cover exactly the backend's $mutatingActions
    $src = [IO.File]::ReadAllText($backend)
    $m = [regex]::Match($src, '\$mutatingActions\s*=\s*@\(([^)]*)\)')
    $listed = @([regex]::Matches($m.Groups[1].Value, "'([a-z-]+)'") | ForEach-Object { $_.Groups[1].Value })
    Check 'table covers every $mutatingActions member' ((($listed | Sort-Object) -join ',') -eq (($table.Keys | Sort-Object) -join ',')) "backend: $($listed -join ',')"

    $lockDir = Join-Path ([IO.Path]::GetTempPath()) ('.sgb-lock-' + ($fx.RemoteRoot -replace '[^a-zA-Z0-9]', '_'))
    foreach ($act in $table.Keys) {
        $kind = $table[$act][0]; $bargs = @($table[$act][1]) + @('-DryRun')
        $before = Get-State $fx $lockDir
        $logBefore = @(Get-FixtureStubCalls $fx).Count
        $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action $act -BackendArgs $bargs
        $after = Get-State $fx $lockDir
        $calls = @(Get-FixtureStubCalls $fx | Select-Object -Skip $logBefore)
        $out = $r.Output -join ' | '
        $same = ($before.Nas -eq $after.Nas) -and ($before.Upstream -eq $after.Upstream) -and ($before.Clone -eq $after.Clone) -and ($before.Lock -eq $after.Lock)
        Check "$act ($kind): state before == after (NAS tree/index/refs, upstream refs, clone, lock)" $same $out
        $bad = @($calls | Where-Object { $_ -like 'scp *' -or ($_ -like 'ssh *' -and $_ -match $writeRx) })
        Check "$act ($kind): no write-type remote command and no scp" ($bad.Count -eq 0) ($bad -join ' || ')
        $res = Get-Result $r
        $has = ($null -ne $res) -and (@($fields | Where-Object { $res.PSObject.Properties.Name -notcontains $_ }).Count -eq 0)
        Check "$act ($kind): last output line is JSON with all 12 fields" $has $out
        if ($has) {
            Check "$act ($kind): result action is $act" ($res.action -eq $act) "action=$($res.action)"
            if ($kind -eq 'rehearsal') {
                Check "${act}: rehearsal exits 0, COMPLETED, DRYRUN_OK, nothing published, no side effects, no commit" (($r.ExitCode -eq 0) -and $res.status -eq 'COMPLETED' -and $res.code -eq 'DRYRUN_OK' -and $res.published -eq $false -and @($res.side_effects).Count -eq 0 -and $null -eq $res.commit) "exit=$($r.ExitCode) status=$($res.status) code=$($res.code) $out"
                Check "${act}: rehearsal prints the plan (DRY RUN)" (($r.Output -join "`n") -match 'DRY RUN')
            } else {
                Check "${act}: blocked exits non-zero, BLOCKED, DRYRUN_UNSUPPORTED, names a safe next action" (($r.ExitCode -ne 0) -and $res.status -eq 'BLOCKED' -and $res.code -eq 'DRYRUN_UNSUPPORTED' -and "$($res.safe_next_action)".Length -gt 0) "exit=$($r.ExitCode) status=$($res.status) code=$($res.code) $out"
            }
        } else {
            Check "$act ($kind): exit code is $(if ($kind -eq 'rehearsal') { '0' } else { 'non-zero' })" (($kind -eq 'rehearsal') -eq ($r.ExitCode -eq 0)) "exit=$($r.ExitCode)"
        }
    }
    # control: the snapshot can see a real change (a real remove, no -DryRun, changes the NAS tree)
    $b = Get-State $fx $lockDir
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action remove -BackendArgs @('-RemotePath', 'del.txt')
    $a = Get-State $fx $lockDir
    Check 'control: a real remove changes the snapshot (the comparison can discriminate)' (($b.Nas -ne $a.Nas) -and ($r.ExitCode -eq 0)) ($r.Output -join ' | ')
} finally { Remove-OfflineFixture $fx }
if ($script:fail -gt 0) { Write-Host "FAILED: $($script:fail)"; exit 1 }
Write-Host 'PASS'; exit 0
