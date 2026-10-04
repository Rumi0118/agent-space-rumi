# git-sync-local-convergence.tests.ps1
# Exercises synology-agent-script.ps1 -Action git-sync-ff / git-sync-test-merge, plus the
# shared New-SyncBackupBranch helper, against pure local bare-repo fixtures -- no SSH/NAS
# dependency (same convention as tests/git-sync-status.tests.ps1).
#
# Usage: -Only ff-fast-forward | ff-safe-failure | shared-backup-helper |
#               test-merge-conflict | test-merge-clean-align | test-merge-differs-stop | all
#        (default: all)
# Exit: 0 pass, 1 fail

param([string]$Only = 'all')

$ErrorActionPreference = 'Stop'
$failures = @()
$root = Join-Path $PSScriptRoot '..'
$scriptPath = Join-Path $root 'script\synology-agent-script.ps1'

if (-not (Test-Path -LiteralPath $scriptPath)) {
    Write-Host "[FAIL] 1 issue(s):"
    Write-Host "  - synology-agent-script.ps1 missing: $scriptPath"
    exit 1
}

function New-TempDir {
    $p = Join-Path ([IO.Path]::GetTempPath()) ("gslc-test-" + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $p | Out-Null
    return $p
}

function Invoke-GitQuiet {
    # Native git calls emit routine chatter on stderr (e.g. "cloned an empty
    # repository"); under $ErrorActionPreference='Stop' that becomes a
    # terminating error once redirected. Flip EAP to 'Continue' around the
    # call (same pattern as synology-git-backend.ps1's Invoke-SSH).
    param([string[]]$GitArgs)
    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { & git @GitArgs 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
}

function New-BareFixture {
    # <tmp>/nas.git = bare repo standing in for the NAS working tree's origin;
    # <tmp>/clone   = local clone with origin -> nas.git (plain local-path remote, no SSH);
    # <tmp>/seed    = separate working copy also pointed at nas.git, used to push
    #                 NAS-side-only commits the clone hasn't fetched yet.
    $tmp = New-TempDir
    $nas = Join-Path $tmp 'nas.git'
    $clone = Join-Path $tmp 'clone'
    $seed = Join-Path $tmp 'seed'

    Invoke-GitQuiet @('init', '-q', '--bare', $nas)
    Invoke-GitQuiet @('init', '-q', '-b', 'master', $seed)

    Push-Location $seed
    try {
        git config user.email test@example.com
        git config user.name test
        Set-Content -Path (Join-Path $seed 'f.txt') -Value 'v1' -NoNewline -Encoding ASCII
        git add -A
        git commit -q -m init
        git remote add origin $nas
        Invoke-GitQuiet @('push', '-q', 'origin', 'HEAD:master')
    } finally { Pop-Location }

    Invoke-GitQuiet @('clone', '-q', $nas, $clone)
    Push-Location $clone
    try {
        git config user.email test@example.com
        git config user.name test
        Invoke-GitQuiet @('checkout', '-q', '-B', 'master')
    } finally { Pop-Location }

    return [ordered]@{ tmp = $tmp; nas = $nas; clone = $clone; seed = $seed }
}

function Remove-Fixture($f) {
    if ($f -and (Test-Path $f.tmp)) { Remove-Item $f.tmp -Recurse -Force -ErrorAction SilentlyContinue }
}

function Push-ExtraCommitToNas {
    # Simulates a NAS-side-only change: commits via the seed working copy
    # (also pointed at nas.git) and pushes, without the clone fetching it.
    param($Fixture, [string]$FileName = 'f.txt', [string]$Content = 'v2-nas')
    Push-Location $Fixture.seed
    try {
        Invoke-GitQuiet @('checkout', '-q', 'master')
        Invoke-GitQuiet @('pull', '-q', 'origin', 'master')
        Set-Content -Path (Join-Path $Fixture.seed $FileName) -Value $Content -NoNewline -Encoding ASCII
        git add -A
        git commit -q -m "nas-side update: $FileName=$Content"
        Invoke-GitQuiet @('push', '-q', 'origin', 'HEAD:master')
    } finally { Pop-Location }
}

function Get-NasTipSha {
    param($Fixture, [string]$Branch = 'master')
    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { return (& git --git-dir $Fixture.nas rev-parse $Branch 2>&1 | Select-Object -Last 1) } finally { $ErrorActionPreference = $prevEAP }
}

function Get-CloneHeadSha {
    param($Fixture)
    Push-Location $Fixture.clone
    try { return (& git rev-parse HEAD | Select-Object -Last 1) } finally { Pop-Location }
}

function Invoke-GitSyncFf {
    param([string]$ClonePath, [string]$Branch = 'master')
    $cmdArgs = @('-NoProfile','-ExecutionPolicy','Bypass','-File',$scriptPath,
                 '-Action','git-sync-ff','-RepoName','fixture-repo',
                 '-ClonePath',$ClonePath,'-Branch',$Branch)
    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { $out = & powershell.exe @cmdArgs 2>&1 } finally { $ErrorActionPreference = $prevEAP }
    return ($out -join "`n")
}

function Invoke-GitSyncTestMerge {
    param([string]$ClonePath, [string]$Branch = 'master')
    $cmdArgs = @('-NoProfile','-ExecutionPolicy','Bypass','-File',$scriptPath,
                 '-Action','git-sync-test-merge','-RepoName','fixture-repo',
                 '-ClonePath',$ClonePath,'-Branch',$Branch)
    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { $out = & powershell.exe @cmdArgs 2>&1 } finally { $ErrorActionPreference = $prevEAP }
    return ($out -join "`n")
}

function Add-LocalCommit {
    # Adds a local-only commit in the clone (not pushed) -- used to create
    # divergence (local-only content alongside new NAS-side commits).
    param($Fixture, [string]$FileName = 'local-only.txt', [string]$Content = 'local-v1', [switch]$AllowEmpty)
    Push-Location $Fixture.clone
    try {
        if ($AllowEmpty) {
            git commit -q --allow-empty -m 'local no-op commit'
        } else {
            Set-Content -Path (Join-Path $Fixture.clone $FileName) -Value $Content -NoNewline -Encoding ASCII
            git add -A
            git commit -q -m "local change: $FileName=$Content"
        }
    } finally { Pop-Location }
}

function Get-LastJsonLine {
    # Script output may include leading chatter; the JSON payload is always
    # the last non-empty line written via ConvertTo-Json -Compress.
    param([string]$Text)
    $lines = @($Text -split "`n" | Where-Object { $_.Trim() -ne '' })
    if ($lines.Count -eq 0) { return $null }
    try { return ($lines[-1] | ConvertFrom-Json) } catch { return $null }
}

if ($Only -eq 'ff-fast-forward' -or $Only -eq 'all') {
    $f = New-BareFixture
    try {
        Push-ExtraCommitToNas -Fixture $f
        $nasTipSha = Get-NasTipSha -Fixture $f

        $out = Invoke-GitSyncFf -ClonePath $f.clone -Branch 'master'
        $parsed = Get-LastJsonLine -Text $out

        if (-not $parsed) {
            $failures += "ff-fast-forward: output not valid JSON -- $out"
        } else {
            if ($parsed.ok -ne $true) { $failures += "ff-fast-forward: expected ok=true, got $($parsed.ok) -- $out" }
            if ($parsed.head_sha -ne $nasTipSha) { $failures += "ff-fast-forward: expected head_sha=$nasTipSha, got $($parsed.head_sha)" }
        }

        Push-Location $f.clone
        try {
            $headSha = (& git rev-parse HEAD | Select-Object -Last 1)
            if ($headSha -ne $nasTipSha) { $failures += "ff-fast-forward: clone HEAD not fast-forwarded -- expected $nasTipSha got $headSha" }

            $statusLines = @(& git status --porcelain | Where-Object { $_ -ne '' })
            if ($statusLines.Count -gt 0) { $failures += "ff-fast-forward: expected clean working tree after ff, got -- $statusLines" }

            $parents = @(& git cat-file -p HEAD | Select-String '^parent ')
            if ($parents.Count -gt 1) { $failures += "ff-fast-forward: HEAD is a merge commit (ff-only must not create one) -- $parents" }
        } finally { Pop-Location }
    } finally { Remove-Fixture $f }
}

if ($Only -eq 'ff-safe-failure' -or $Only -eq 'all') {
    $f = New-BareFixture
    try {
        Push-ExtraCommitToNas -Fixture $f
        Add-LocalCommit -Fixture $f -FileName 'local-only.txt' -Content 'local-v1'
        $cloneHeadBefore = Get-CloneHeadSha -Fixture $f

        $out = Invoke-GitSyncFf -ClonePath $f.clone -Branch 'master'
        $parsed = Get-LastJsonLine -Text $out

        if (-not $parsed) {
            $failures += "ff-safe-failure: output not valid JSON -- $out"
        } else {
            if ($parsed.ok -ne $false) { $failures += "ff-safe-failure: expected ok=false, got $($parsed.ok) -- $out" }
            if ($parsed.reason -ne 'not-fast-forwardable') { $failures += "ff-safe-failure: expected reason=not-fast-forwardable, got $($parsed.reason)" }
        }

        Push-Location $f.clone
        try {
            $headSha = (& git rev-parse HEAD | Select-Object -Last 1)
            if ($headSha -ne $cloneHeadBefore) { $failures += "ff-safe-failure: clone HEAD changed -- expected untouched $cloneHeadBefore got $headSha" }

            $statusLines = @(& git status --porcelain | Where-Object { $_ -ne '' })
            if ($statusLines.Count -gt 0) { $failures += "ff-safe-failure: expected clean/untouched working tree, got -- $statusLines" }

            if (-not (Test-Path (Join-Path $f.clone 'local-only.txt'))) { $failures += "ff-safe-failure: local-only.txt disappeared -- repo was mutated" }
        } finally { Pop-Location }
    } finally { Remove-Fixture $f }
}

if ($Only -eq 'shared-backup-helper' -or $Only -eq 'all') {
    $f = New-BareFixture
    try {
        . $scriptPath -Action describe | Out-Null

        $initialSha = Get-CloneHeadSha -Fixture $f
        Add-LocalCommit -Fixture $f -FileName 'extra.txt' -Content 'extra-v1'
        $tipSha = Get-CloneHeadSha -Fixture $f

        $funcInfo = Get-Command New-SyncBackupBranch -ErrorAction SilentlyContinue
        if (-not $funcInfo) {
            $failures += "shared-backup-helper: New-SyncBackupBranch function not found after dot-sourcing the script"
        } else {
            $result = New-SyncBackupBranch -ClonePath $f.clone -AtCommit $tipSha -TargetRef $initialSha -Branch 'master'

            Push-Location $f.clone
            try {
                $branches = @(& git branch --list 'backup/pre-sync-*' | ForEach-Object { $_.Trim(' *') })
                if ($branches.Count -ne 1) {
                    $failures += "shared-backup-helper: expected exactly 1 backup branch, got $($branches.Count) -- $branches"
                } elseif ($branches[0] -notmatch '^backup/pre-sync-\d{8}-\d{6}$') {
                    $failures += "shared-backup-helper: backup branch name doesn't match pattern -- $($branches[0])"
                } else {
                    $backupSha = (& git rev-parse $branches[0] | Select-Object -Last 1)
                    if ($backupSha -ne $tipSha) { $failures += "shared-backup-helper: backup branch doesn't point at AtCommit -- expected $tipSha got $backupSha" }
                }

                $headSha = (& git rev-parse HEAD | Select-Object -Last 1)
                if ($headSha -ne $initialSha) { $failures += "shared-backup-helper: working branch HEAD not re-pointed to TargetRef -- expected $initialSha got $headSha" }

                $currentBranch = (& git rev-parse --abbrev-ref HEAD | Select-Object -Last 1)
                if ($currentBranch -ne 'master') { $failures += "shared-backup-helper: expected checked-out branch 'master', got $currentBranch" }
            } finally { Pop-Location }
        }
    } finally { Remove-Fixture $f }
}

if ($Only -eq 'test-merge-conflict' -or $Only -eq 'all') {
    $f = New-BareFixture
    try {
        Push-ExtraCommitToNas -Fixture $f -FileName 'f.txt' -Content 'nas-v2'
        Add-LocalCommit -Fixture $f -FileName 'f.txt' -Content 'local-v2'
        $cloneHeadBefore = Get-CloneHeadSha -Fixture $f

        $out = Invoke-GitSyncTestMerge -ClonePath $f.clone -Branch 'master'
        $parsed = Get-LastJsonLine -Text $out

        if (-not $parsed) {
            $failures += "test-merge-conflict: output not valid JSON -- $out"
        } else {
            if ($parsed.ok -ne $false) { $failures += "test-merge-conflict: expected ok=false, got $($parsed.ok) -- $out" }
            if ($parsed.reason -ne 'conflict') { $failures += "test-merge-conflict: expected reason=conflict, got $($parsed.reason)" }
            $conflicted = @($parsed.conflicted_files)
            if ($conflicted -notcontains 'f.txt') { $failures += "test-merge-conflict: expected conflicted_files to contain f.txt, got $($conflicted -join ',')" }
            if (-not $parsed.local_only_commits -or $parsed.local_only_commits.Count -eq 0) { $failures += "test-merge-conflict: expected non-empty local_only_commits" }
            if (-not $parsed.nas_only_commits -or $parsed.nas_only_commits.Count -eq 0) { $failures += "test-merge-conflict: expected non-empty nas_only_commits" }
        }

        Push-Location $f.clone
        try {
            $headSha = (& git rev-parse HEAD | Select-Object -Last 1)
            if ($headSha -ne $cloneHeadBefore) { $failures += "test-merge-conflict: clone HEAD changed -- expected untouched $cloneHeadBefore got $headSha" }

            $statusLines = @(& git status --porcelain | Where-Object { $_ -ne '' })
            if ($statusLines.Count -gt 0) { $failures += "test-merge-conflict: expected clean working tree after abort, got -- $statusLines" }

            if (Test-Path (Join-Path $f.clone '.git\MERGE_HEAD')) { $failures += "test-merge-conflict: MERGE_HEAD still present -- trial merge not aborted" }

            $content = Get-Content -Raw (Join-Path $f.clone 'f.txt')
            if ($content -ne 'local-v2') { $failures += "test-merge-conflict: f.txt content changed -- expected local-v2, got $content" }
        } finally { Pop-Location }
    } finally { Remove-Fixture $f }
}

if ($Only -eq 'test-merge-clean-align' -or $Only -eq 'all') {
    $f = New-BareFixture
    try {
        Add-LocalCommit -Fixture $f -AllowEmpty
        $preMergeHead = Get-CloneHeadSha -Fixture $f
        Push-ExtraCommitToNas -Fixture $f -FileName 'f.txt' -Content 'nas-v2'
        $nasTipSha = Get-NasTipSha -Fixture $f

        $out = Invoke-GitSyncTestMerge -ClonePath $f.clone -Branch 'master'
        $parsed = Get-LastJsonLine -Text $out

        if (-not $parsed) {
            $failures += "test-merge-clean-align: output not valid JSON -- $out"
        } else {
            if ($parsed.ok -ne $true) { $failures += "test-merge-clean-align: expected ok=true, got $($parsed.ok) -- $out" }
            if ($parsed.reason -ne 'aligned') { $failures += "test-merge-clean-align: expected reason=aligned, got $($parsed.reason)" }
            if (-not $parsed.backup_branch -or $parsed.backup_branch -notmatch '^backup/pre-sync-\d{8}-\d{6}$') {
                $failures += "test-merge-clean-align: backup_branch missing or malformed -- $($parsed.backup_branch)"
            }
        }

        Push-Location $f.clone
        try {
            $headSha = (& git rev-parse HEAD | Select-Object -Last 1)
            if ($headSha -ne $nasTipSha) { $failures += "test-merge-clean-align: clone HEAD not aligned to NAS tip -- expected $nasTipSha got $headSha" }

            if ($parsed -and $parsed.backup_branch) {
                $backupSha = (& git rev-parse $parsed.backup_branch | Select-Object -Last 1)
                if ($backupSha -ne $preMergeHead) { $failures += "test-merge-clean-align: backup branch doesn't point at pre-merge HEAD -- expected $preMergeHead got $backupSha" }
            }

            $statusLines = @(& git status --porcelain | Where-Object { $_ -ne '' })
            if ($statusLines.Count -gt 0) { $failures += "test-merge-clean-align: expected clean working tree, got -- $statusLines" }

            if (Test-Path (Join-Path $f.clone '.git\MERGE_HEAD')) { $failures += "test-merge-clean-align: MERGE_HEAD still present -- trial merge not aborted before align" }
        } finally { Pop-Location }
    } finally { Remove-Fixture $f }
}

if ($Only -eq 'test-merge-differs-stop' -or $Only -eq 'all') {
    $f = New-BareFixture
    try {
        Add-LocalCommit -Fixture $f -FileName 'local-only.txt' -Content 'local-v1'
        $cloneHeadBefore = Get-CloneHeadSha -Fixture $f
        Push-ExtraCommitToNas -Fixture $f -FileName 'f.txt' -Content 'nas-v2'

        $out = Invoke-GitSyncTestMerge -ClonePath $f.clone -Branch 'master'
        $parsed = Get-LastJsonLine -Text $out

        if (-not $parsed) {
            $failures += "test-merge-differs-stop: output not valid JSON -- $out"
        } else {
            if ($parsed.ok -ne $false) { $failures += "test-merge-differs-stop: expected ok=false, got $($parsed.ok) -- $out" }
            if ($parsed.reason -ne 'clean-but-differs') { $failures += "test-merge-differs-stop: expected reason=clean-but-differs, got $($parsed.reason)" }
            if ($parsed.backup_branch) { $failures += "test-merge-differs-stop: expected no backup_branch (no auto-alignment), got $($parsed.backup_branch)" }
        }

        Push-Location $f.clone
        try {
            $headSha = (& git rev-parse HEAD | Select-Object -Last 1)
            if ($headSha -ne $cloneHeadBefore) { $failures += "test-merge-differs-stop: clone HEAD changed -- expected untouched $cloneHeadBefore got $headSha" }

            $branches = @(& git branch --list 'backup/pre-sync-*')
            if ($branches.Count -gt 0) { $failures += "test-merge-differs-stop: unexpected backup branch created -- $branches" }

            $statusLines = @(& git status --porcelain | Where-Object { $_ -ne '' })
            if ($statusLines.Count -gt 0) { $failures += "test-merge-differs-stop: expected clean working tree after abort, got -- $statusLines" }

            if (Test-Path (Join-Path $f.clone '.git\MERGE_HEAD')) { $failures += "test-merge-differs-stop: MERGE_HEAD still present -- trial merge not aborted" }

            if (-not (Test-Path (Join-Path $f.clone 'local-only.txt'))) { $failures += "test-merge-differs-stop: local-only.txt disappeared -- repo was mutated" }

            $fContent = Get-Content -Raw (Join-Path $f.clone 'f.txt')
            if ($fContent -ne 'v1') { $failures += "test-merge-differs-stop: f.txt changed -- expected original v1, got $fContent (repo was mutated/aligned)" }
        } finally { Pop-Location }
    } finally { Remove-Fixture $f }
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f2 in $failures) { Write-Host ("  - " + $f2) }
    exit 1
}
Write-Host "[PASS] git-sync-local-convergence ($Only)"
exit 0
