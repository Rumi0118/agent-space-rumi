# git-sync-upload-ahead.tests.ps1
# Branch 4 (local-ahead-upload-glue, 2026-10-02) -- verifies the new
# synology-agent-script.ps1 -Action git-sync-upload-ahead, which glues the
# local LOCAL_AHEAD convergence path to Branch 3's NAS-side sync-upload-ahead
# action on synology-git-backend.ps1.
#
# Items 1-4 run fully offline against local bare-repo fixtures with a STUB
# backend script substituted via -ConfigPath (same isolation technique as
# tests/git-sync-local-convergence.tests.ps1's no-SSH-dependency bare
# fixtures) -- no network, no real synology-git-backend.ps1 invocation.
# Item 5 is the sole live-SSH scenario, against a disposable NAS repo path
# (same technique as synology-git-backend's nas-sync-actions.tests.ps1
# no-crlf-pollution case).
#
# Usage: -Only git-show-lf-normalization | trailing-blank-lines-preserved |
#               binary-png-roundtrip-exact | binary-exe-roundtrip-exact |
#               filemap-and-delete-dispatch |
#               local-align-after-success | dirty-worktree-aborts |
#               force-forwarded | tempworktree-forwarded | base-commit-forwarded | diverged-refused | fetch-failed-refused |
#               main-tree-lags-upstream-refused | lagging-main-tree-merge-ff | diverged-rebase-publish | align-to-published-tip |
#               unpublished-local-commit-kept | merge-ff-refused-stops | failure-records-in-queue-sheet | e2e-tempworktree-lag-heal |
#               end-to-end-disposable-repo-lf-roundtrip |
#               e2e-modify-tracked-file | all
#        (default: all)
# Exit: 0 pass, 1 fail

param([string]$Only = 'all')

$ErrorActionPreference = 'Stop'
$script:failures = @()
$root = Join-Path $PSScriptRoot '..'
$scriptPath = Join-Path $root 'script\synology-agent-script.ps1'

function Assert-True {
    param([bool]$Condition, [string]$Note)
    if (-not $Condition) { $script:failures += $Note }
}

function Assert-Equal {
    param($Expected, $Actual, [string]$Note)
    if ($Expected -ne $Actual) { $script:failures += "$Note -- expected [$Expected] actual [$Actual]" }
}

function New-TempDir {
    $p = Join-Path ([IO.Path]::GetTempPath()) ("gsua-test-" + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $p | Out-Null
    return $p
}

function Invoke-GitQuiet {
    param([string[]]$GitArgs)
    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { & git @GitArgs 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
}

function New-StubConfig {
    # Writes a config.json pointing synologyGitBackendPath at a STUB script
    # (not the real synology-git-backend.ps1) so items 1-4 never touch the
    # network. The stub captures every FileMapFile entry's raw bytes plus
    # -DeletePaths/-RemoteRoot into $CaptureDir/report.json, appends one line
    # per invocation to $CaptureDir/invocations.log (so tests can assert a
    # single-dispatch invariant), and -- when $PushSimSource/$PushSimTarget
    # are supplied -- pushes the calling clone's current branch into the
    # bare "nas" fixture to simulate "the NAS commit succeeded and is now
    # fetchable", so the local-align step has something real to fetch.
    param([string]$TmpDir, [string]$CaptureDir, [string]$PushSimSource, [string]$PushSimTarget, [string]$PushSimBranch)

    $stubPath = Join-Path $TmpDir 'stub-backend.ps1'
    $stubLines = @(
        'param(',
        '    [string]$Action,',
        '    [string]$RemoteHost,',
        '    [int]$Port,',
        '    [string]$SshUser,',
        '    [string]$SshKey,',
        '    [string]$RemoteRoot,',
        '    [string]$FileMapFile,',
        '    [string]$DeletePaths,',
        '    [string]$Message,',
        '    [string]$MessageFile,',
        '    [switch]$Force,',
        '    [string]$BaseCommit,',
        '    [switch]$TempWorktree,',
        '    [string]$BranchName,',
        '    [string]$Commit',
        ')',
        '$ErrorActionPreference = ''Stop''',
        '# v1.3.9: the wrapper reads the real upstream tip from the NAS leg first. Answered without touching invocations.log / report.json.',
        '# v1.4.0: the wrapper reads it again after the upload, so with GSUA_STUB_LIVE_ORIGIN (the clone''s origin, a bare repo that stands for both',
        '# the main tree and upstream) the answer follows that repo live; GSUA_STUB_UPSTREAM_OVERRIDE still pins a lagging main tree.',
        'if ($Action -eq ''nas-rev-sync'') {',
        '    $tipSha = $env:GSUA_STUB_UPSTREAM_SHA',
        '    $headSha = $(if ($env:GSUA_STUB_MAIN_HEAD) { $env:GSUA_STUB_MAIN_HEAD } else { $tipSha })',
        '    if ($env:GSUA_STUB_LIVE_ORIGIN -and -not $env:GSUA_STUB_UPSTREAM_OVERRIDE) {',
        '        $lsr = (& git ls-remote $env:GSUA_STUB_LIVE_ORIGIN refs/heads/master 2>$null | Select-Object -First 1)',
        '        if ($lsr) { $tipSha = ("$lsr" -split ''\s+'')[0]; $headSha = $tipSha }',
        '    }',
        '    Write-Output ((@{ dirty = $false; dirty_files = @(); head_sha = $headSha; upstream_sha = $tipSha; ahead = 0; behind = 0; counts_known = $true } | ConvertTo-Json -Compress))',
        '    exit 0',
        '}',
        '# v1.4.0: merge-ff (the wrapper heals a lagging main tree) and verify-published are answered without touching invocations.log; v1.8.0: so is record-note (the wrapper records its own failures).',
        'if ($Action -eq ''merge-ff'' -or $Action -eq ''verify-published'' -or $Action -eq ''record-note'') { exit 0 }',
        '$captureDir = $env:GSUA_STUB_CAPTURE_DIR',
        'if (-not $captureDir) { Write-Error "GSUA_STUB_CAPTURE_DIR not set"; exit 9 }',
        'New-Item -ItemType Directory -Path $captureDir -Force | Out-Null',
        'Add-Content -Path (Join-Path $captureDir ''invocations.log'') -Value ([DateTimeOffset]::UtcNow.ToString(''o''))',
        '',
        '$report = [ordered]@{ action = $Action; remote_root = $RemoteRoot; delete_paths = $DeletePaths; force = $Force.IsPresent; base_commit = $BaseCommit; temp_worktree = $TempWorktree.IsPresent; message_text = $(if ($MessageFile -and (Test-Path $MessageFile)) { [IO.File]::ReadAllText($MessageFile, [Text.Encoding]::UTF8) } else { $Message }); entries = @() }',
        'if ($FileMapFile -and (Test-Path $FileMapFile)) {',
        '    $fmJson = [IO.File]::ReadAllText($FileMapFile, [Text.Encoding]::UTF8)',
        '    $fmParsed = ConvertFrom-Json -InputObject $fmJson',
        '    $entries = @($fmParsed)',
        '    foreach ($e in $entries) {',
        '        $bytes = [IO.File]::ReadAllBytes($e.local)',
        '        $hex = ($bytes | ForEach-Object { $_.ToString(''x2'') }) -join '' ''',
        '        $hasBom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)',
        '        $report.entries += [ordered]@{ remote = $e.remote; hex = $hex; has_bom = $hasBom }',
        '    }',
        '}',
        '[IO.File]::WriteAllText((Join-Path $captureDir ''report.json''), ($report | ConvertTo-Json -Depth 6), [Text.UTF8Encoding]::new($false))',
        '',
        '$pushSrc = $env:GSUA_STUB_PUSH_SOURCE',
        '$pushTgt = $env:GSUA_STUB_PUSH_TARGET',
        '$pushBr  = $env:GSUA_STUB_PUSH_BRANCH',
        'if ($pushSrc -and $pushTgt -and $pushBr) {',
        '    $prevEAP = $ErrorActionPreference; $ErrorActionPreference = ''Continue''',
        '    try { & git --git-dir (Join-Path $pushSrc ''.git'') push -q -f $pushTgt "HEAD:refs/heads/$pushBr" 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }',
        '}',
        '',
        'Write-Output "OK stub sync-upload-ahead: $($report.entries.Count) file(s), deletes=[$DeletePaths]"',
        'exit 0'
    )
    [IO.File]::WriteAllText($stubPath, ($stubLines -join "`n"), [Text.UTF8Encoding]::new($false))

    $cfg = [ordered]@{
        remoteHost             = 'stub-host'
        port                   = 1
        sshUser                = 'stub'
        sshKey                 = 'stub-key'
        remoteRoot             = '/stub/root'
        remoteSkillsPrefix     = '03-skills'
        localSkillsDir         = $TmpDir
        synologyGitBackendPath = $stubPath
        skillsManagerPath      = $stubPath
    }
    $cfgPath = Join-Path $TmpDir 'config.json'
    [IO.File]::WriteAllText($cfgPath, ($cfg | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
    return $cfgPath
}

function New-BareFixture {
    $tmp = New-TempDir
    $nas = Join-Path $tmp 'nas.git'
    $clone = Join-Path $tmp 'clone'
    $seed = Join-Path $tmp 'seed'

    Invoke-GitQuiet @('init', '-q', '--bare', $nas)
    Invoke-GitQuiet @('init', '-q', '-b', 'master', $seed)

    Push-Location $seed
    try {
        git config core.autocrlf false
        git config user.email test@example.com
        git config user.name test
        [IO.File]::WriteAllText((Join-Path $seed 'keep.txt'), "keep`n", [Text.UTF8Encoding]::new($false))
        [IO.File]::WriteAllText((Join-Path $seed 'gone.txt'), "gone`n", [Text.UTF8Encoding]::new($false))
        [IO.File]::WriteAllText((Join-Path $seed 'caf.txt'), "line-one`nline-two`n", [Text.UTF8Encoding]::new($false))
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
        # The ambient (machine-global) git config may have core.autocrlf=true,
        # which would have CRLF-polluted this clone's working-tree checkout at
        # clone time -- for every file, not just whichever one a scenario means
        # to test. Force autocrlf off and re-checkout from HEAD so the working
        # tree starts byte-exact with the (LF-only) committed blobs, uniformly
        # for every scenario. Scenarios that deliberately want autocrlf-induced
        # CRLF pollution (e.g. git-show-lf-normalization) apply that on top of
        # this clean baseline themselves, scoped to only the file they target.
        git config core.autocrlf false
        Invoke-GitQuiet @('checkout', '-q', '-B', 'master')
        Invoke-GitQuiet @('checkout', '-f', 'HEAD', '--', '.')
    } finally { Pop-Location }

    return [ordered]@{ tmp = $tmp; nas = $nas; clone = $clone; seed = $seed }
}

function Invoke-GitSyncUploadAhead {
    param([string]$ClonePath, [string]$RemoteRoot = '/stub/root', [string]$Branch = 'master', [string]$ConfigPath, [switch]$TempWorktree)
    $cmdArgs = @('-NoProfile','-ExecutionPolicy','Bypass','-File',$scriptPath,
                 '-Action','git-sync-upload-ahead','-RepoName','fixture-repo',
                 '-ClonePath',$ClonePath,'-RemoteRoot',$RemoteRoot,'-Branch',$Branch)
    if ($ConfigPath) { $cmdArgs += @('-ConfigPath', $ConfigPath) }
    if ($TempWorktree) { $cmdArgs += '-TempWorktree' }
    # The stub backend answers nas-rev-sync with this sha as the real upstream tip: what the clone's origin holds for <branch> right now
    # (the wrapper fetches it itself), unless a case sets GSUA_STUB_UPSTREAM_OVERRIDE (a lagging main tree).
    $prevTip = $env:GSUA_STUB_UPSTREAM_SHA
    $mainTip = ''
    $prevEapTip = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try {
        $lsr = (& git -C $ClonePath ls-remote origin "refs/heads/$Branch" 2>$null | Select-Object -First 1)
        $mainTip = if ($lsr) { ("$lsr" -split '\s+')[0] } else { ("$(& git -C $ClonePath rev-parse --verify "origin/$Branch^{commit}" 2>$null)").Trim() }
    } finally { $ErrorActionPreference = $prevEapTip }
    $tipNow = if ($env:GSUA_STUB_UPSTREAM_OVERRIDE) { $env:GSUA_STUB_UPSTREAM_OVERRIDE } else { $mainTip }
    # v1.4.0: the wrapper only aligns onto an origin that holds the published commit, so the stub backend simulates the NAS side of the upload
    # (pushes the clone's HEAD into origin) unless a case sets its own GSUA_STUB_PUSH_* values.
    $savedPush = @{}
    foreach ($pn in @('GSUA_STUB_PUSH_SOURCE', 'GSUA_STUB_PUSH_TARGET', 'GSUA_STUB_PUSH_BRANCH')) { $savedPush[$pn] = [Environment]::GetEnvironmentVariable($pn) }
    if (-not $env:GSUA_STUB_PUSH_SOURCE) {
        $env:GSUA_STUB_PUSH_SOURCE = $ClonePath
        $env:GSUA_STUB_PUSH_TARGET = ("$(& git -C $ClonePath remote get-url origin 2>$null)").Trim()
        $env:GSUA_STUB_PUSH_BRANCH = $Branch
    }
    $prevLive = $env:GSUA_STUB_LIVE_ORIGIN
    $env:GSUA_STUB_LIVE_ORIGIN = ("$(& git -C $ClonePath remote get-url origin 2>$null)").Trim()
    $prevMain = $env:GSUA_STUB_MAIN_HEAD
    $env:GSUA_STUB_MAIN_HEAD = $mainTip
    $env:GSUA_STUB_UPSTREAM_SHA = $tipNow
    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { $out = & powershell.exe @cmdArgs 2>&1 } finally { $ErrorActionPreference = $prevEAP; $env:GSUA_STUB_UPSTREAM_SHA = $prevTip; $env:GSUA_STUB_MAIN_HEAD = $prevMain; $env:GSUA_STUB_LIVE_ORIGIN = $prevLive; foreach ($pn in $savedPush.Keys) { [Environment]::SetEnvironmentVariable($pn, $savedPush[$pn]) } }
    return [ordered]@{ out = ($out -join "`n"); exit_code = $LASTEXITCODE }
}

# =========================================================================
if ($Only -eq 'git-show-lf-normalization' -or $Only -eq 'all') {
    Write-Host "--- git-show-lf-normalization ---"
    $fx = New-BareFixture
    $capDir = Join-Path $fx.tmp 'capture'
    try {
        Push-Location $fx.clone
        try {
            # autocrlf=true + a forced re-checkout: the on-disk working-tree
            # copy of caf.txt becomes CRLF even though the blob git stores
            # (and what `git show HEAD:caf.txt` returns) stays LF -- this is
            # the exact discriminating condition the item exists to catch.
            #
            # `git checkout -f HEAD -- <path>` alone is NOT enough here: once
            # New-BareFixture's baseline normalize has already made the
            # working-tree file's stat/content match what the index records,
            # git's racy-stat-cache optimization treats a same-blob checkout
            # as a no-op and skips re-running the smudge filter -- so toggling
            # autocrlf afterward and re-running checkout silently does
            # nothing. Deleting the file first removes that shortcut: there
            # is nothing on disk for git to consider "already matching", so
            # the checkout is forced to recreate it from the blob through the
            # (now autocrlf=true) smudge filter, producing real CRLF bytes.
            git config core.autocrlf true
            Remove-Item (Join-Path $fx.clone 'caf.txt') -Force
            Invoke-GitQuiet @('checkout', '-f', 'HEAD', '--', 'caf.txt')

            $wtBytes = [IO.File]::ReadAllBytes((Join-Path $fx.clone 'caf.txt'))
            $wtHasCr = ($wtBytes -contains 0x0d)
            Assert-True $wtHasCr "fixture sanity check: working-tree caf.txt must actually contain CR bytes after autocrlf=true re-checkout, otherwise this test can't discriminate git-show vs working-tree reads"

            # Add a local-ahead commit on top (content stored by git is still
            # LF-only because autocrlf normalizes on add regardless of what
            # the edit introduced).
            Add-Content -Path (Join-Path $fx.clone 'caf.txt') -Value 'line-three' -Encoding ASCII
            git add -A
            git commit -q -m "local ahead: touch caf.txt"
        } finally { Pop-Location }

        $env:GSUA_STUB_CAPTURE_DIR = $capDir
        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
        Write-Host $res.out
        Assert-Equal 0 $res.exit_code "git-sync-upload-ahead invocation must succeed"

        $reportPath = Join-Path $capDir 'report.json'
        Assert-True (Test-Path $reportPath) "stub must have been invoked and written report.json"
        if (Test-Path $reportPath) {
            $report = Get-Content $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
            $entry = $report.entries | Where-Object { $_.remote -eq 'caf.txt' } | Select-Object -First 1
            Assert-True ($null -ne $entry) "file-map must include an entry for caf.txt"
            if ($entry) {
                Assert-True ($entry.hex -notmatch '(?i)(^|\s)0d(\s|$)') "uploaded caf.txt content must contain NO 0d (CR) byte -- hex: $($entry.hex)"
                Assert-True (-not $entry.has_bom) "uploaded caf.txt content must have NO UTF-8 BOM"
            }
        }
    } finally {
        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# =========================================================================
if ($Only -eq 'trailing-blank-lines-preserved' -or $Only -eq 'all') {
    Write-Host "--- trailing-blank-lines-preserved ---"
    $fx = New-BareFixture
    $capDir = Join-Path $fx.tmp 'capture'
    try {
        Push-Location $fx.clone
        try {
            git config core.autocrlf false
            # blank.txt ends with TWO newlines (LF blob); crlf-blank.txt is a CRLF blob that ends with two CRLFs.
            [IO.File]::WriteAllBytes((Join-Path $fx.clone 'blank.txt'), [byte[]](0x61,0x0a,0x0a))
            [IO.File]::WriteAllBytes((Join-Path $fx.clone 'crlf-blank.txt'), [byte[]](0x62,0x0d,0x0a,0x0d,0x0a))
            git add -A
            git commit -q -m "local ahead: files ending in blank lines"
        } finally { Pop-Location }

        $env:GSUA_STUB_CAPTURE_DIR = $capDir
        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
        Write-Host $res.out
        Assert-Equal 0 $res.exit_code "git-sync-upload-ahead invocation must succeed"

        $reportPath = Join-Path $capDir 'report.json'
        Assert-True (Test-Path $reportPath) "stub must have been invoked and written report.json"
        if (Test-Path $reportPath) {
            $report = Get-Content $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
            $want = @{ 'blank.txt' = '61 0a 0a'; 'crlf-blank.txt' = '62 0a 0a' }
            foreach ($k in $want.Keys) {
                $entry = $report.entries | Where-Object { $_.remote -eq $k } | Select-Object -First 1
                Assert-True ($null -ne $entry) "file-map must include an entry for $k"
                if ($entry) {
                    $got = ((([string]$entry.hex) -split '\s+' | Where-Object { $_ }) -join ' ').ToLower()
                    Assert-Equal $want[$k] $got "uploaded $k must keep every trailing newline (blob-exact after CRLF->LF)"
                }
            }
        }
    } finally {
        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# v1.7.1: a binary blob (holds a NUL byte, or is not valid UTF-8) must reach the backend byte for byte -- no UTF-8 decode, no
# CR/CRLF->LF, no trailing LF. Before the fix a PNG's 0x89 became EF BF BD and every 0x0D was dropped.
function Test-BinaryRoundtrip {
    param([string]$Name, [byte[]]$Bytes)
    $fx = New-BareFixture
    $capDir = Join-Path $fx.tmp 'capture'
    try {
        Push-Location $fx.clone
        try {
            git config core.autocrlf false
            [IO.File]::WriteAllBytes((Join-Path $fx.clone $Name), $Bytes)
            git add -A
            git commit -q -m "local ahead: binary $Name"
        } finally { Pop-Location }

        $env:GSUA_STUB_CAPTURE_DIR = $capDir
        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
        Write-Host $res.out
        Assert-Equal 0 $res.exit_code "git-sync-upload-ahead invocation must succeed"

        $reportPath = Join-Path $capDir 'report.json'
        Assert-True (Test-Path $reportPath) "stub must have been invoked and written report.json"
        if (Test-Path $reportPath) {
            $report = Get-Content $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
            $entry = $report.entries | Where-Object { $_.remote -eq $Name } | Select-Object -First 1
            Assert-True ($null -ne $entry) "file-map must include an entry for $Name"
            if ($entry) {
                $want = (($Bytes | ForEach-Object { $_.ToString('x2') }) -join ' ')
                $got = ((([string]$entry.hex) -split '\s+' | Where-Object { $_ }) -join ' ').ToLower()
                Assert-Equal $want $got "uploaded $Name must be byte-identical to the committed blob"
            }
        }
    } finally {
        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

if ($Only -eq 'binary-png-roundtrip-exact' -or $Only -eq 'all') {
    Write-Host "--- binary-png-roundtrip-exact ---"
    # PNG signature + IHDR start, then lone CRs and invalid UTF-8 bytes
    Test-BinaryRoundtrip -Name 'sample.png' -Bytes ([byte[]](0x89,0x50,0x4e,0x47,0x0d,0x0a,0x1a,0x0a,0x00,0x00,0x00,0x0d,0x49,0x48,0x44,0x52,0xff,0xfe,0x0d,0x0d,0x80))
}

if ($Only -eq 'binary-exe-roundtrip-exact' -or $Only -eq 'all') {
    Write-Host "--- binary-exe-roundtrip-exact ---"
    # MZ header: every byte is valid ASCII, only the NUL bytes mark it as binary; CRLF and no trailing LF must survive
    Test-BinaryRoundtrip -Name 'sample.exe' -Bytes ([byte[]](0x4d,0x5a,0x00,0x00,0x0d,0x0a,0x41,0x0d,0x0a,0x00,0x42))
}

# =========================================================================
if ($Only -eq 'filemap-and-delete-dispatch' -or $Only -eq 'all') {
    Write-Host "--- filemap-and-delete-dispatch ---"
    $fx = New-BareFixture
    $capDir = Join-Path $fx.tmp 'capture'
    try {
        Push-Location $fx.clone
        try {
            git config core.autocrlf false
            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v2`n", [Text.UTF8Encoding]::new($false))
            [IO.File]::WriteAllText((Join-Path $fx.clone 'new.txt'), "new`n", [Text.UTF8Encoding]::new($false))
            Remove-Item (Join-Path $fx.clone 'gone.txt') -Force
            git add -A
            git commit -q -m "local ahead: modify+add+delete"
        } finally { Pop-Location }

        $env:GSUA_STUB_CAPTURE_DIR = $capDir
        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
        Write-Host $res.out
        Assert-Equal 0 $res.exit_code "git-sync-upload-ahead invocation must succeed"

        $invLogPath = Join-Path $capDir 'invocations.log'
        Assert-True (Test-Path $invLogPath) "stub invocation log must exist"
        if (Test-Path $invLogPath) {
            $invCount = @(Get-Content $invLogPath | Where-Object { $_ -ne '' }).Count
            Assert-Equal 1 $invCount "git-sync-upload-ahead must dispatch to the backend exactly ONCE for a range containing both upload and delete changes"
        }

        $reportPath = Join-Path $capDir 'report.json'
        Assert-True (Test-Path $reportPath) "report.json must exist"
        if (Test-Path $reportPath) {
            $report = Get-Content $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
            $remotes = @($report.entries | ForEach-Object { $_.remote })
            Assert-True ($remotes -contains 'keep.txt') "file-map must include modified keep.txt"
            Assert-True ($remotes -contains 'new.txt') "file-map must include added new.txt"
            Assert-True ($remotes -notcontains 'gone.txt') "file-map must NOT include deleted gone.txt (that goes in -DeletePaths, not the upload map)"
            Assert-True ([string]$report.delete_paths -match '(^|,)\s*gone\.txt\s*(,|$)') "-DeletePaths must contain gone.txt -- actual [$($report.delete_paths)]"
        }
    } finally {
        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
        if ($env:GSUA_DEBUG_KEEP_TMP) { Write-Host "DEBUG keep tmp: $($fx.tmp)" } else { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
    }
}

# =========================================================================
if ($Only -eq 'force-forwarded' -or $Only -eq 'all') {
    Write-Host "--- force-forwarded ---"
    # The backend sync-upload-ahead runs a baseline guard unless -Force is
    # passed. The upload staging path is a fresh GUID per call, so the guard
    # can never find a baseline for an already-tracked file. The action must
    # therefore always forward -Force to the backend.
    $fx = New-BareFixture
    $capDir = Join-Path $fx.tmp 'capture'
    try {
        Push-Location $fx.clone
        try {
            git config core.autocrlf false
            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v2`n", [Text.UTF8Encoding]::new($false))
            git add -A
            git commit -q -m "local ahead: modify tracked file"
        } finally { Pop-Location }

        $env:GSUA_STUB_CAPTURE_DIR = $capDir
        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
        Write-Host $res.out
        Assert-Equal 0 $res.exit_code "git-sync-upload-ahead invocation must succeed"

        $reportPath = Join-Path $capDir 'report.json'
        Assert-True (Test-Path $reportPath) "stub must have been invoked and written report.json"
        if (Test-Path $reportPath) {
            $report = Get-Content $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
            Assert-Equal 'sync-upload-ahead' ([string]$report.action) "backend action must stay sync-upload-ahead"
            Assert-Equal 'True' ([string]$report.force) "backend must receive -Force (stub saw force=[$($report.force)])"
            $remotes = @($report.entries | ForEach-Object { $_.remote })
            Assert-True ($remotes -contains 'keep.txt') "file-map must still include modified keep.txt"
        }
    } finally {
        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# =========================================================================
if ($Only -eq 'tempworktree-forwarded' -or $Only -eq 'all') {
    Write-Host "--- tempworktree-forwarded ---"
    # Opt-in: -TempWorktree is forwarded to the backend; without it the backend must NOT see it.
    # Note the wrapper still always passes -Force (so the backend baseline guard is moot in this mode too).
    foreach ($case in @($true, $false)) {
        $fx = New-BareFixture
        $capDir = Join-Path $fx.tmp 'capture'
        try {
            Push-Location $fx.clone
            try {
                git config core.autocrlf false
                [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v3`n", [Text.UTF8Encoding]::new($false))
                git add -A
                git commit -q -m "local ahead: tempworktree case"
            } finally { Pop-Location }
            $env:GSUA_STUB_CAPTURE_DIR = $capDir
            $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
            if ($case) { $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath -TempWorktree }
            else { $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath }
            Assert-Equal 0 $res.exit_code "tempworktree=$case invocation must succeed"
            $reportPath = Join-Path $capDir 'report.json'
            Assert-True (Test-Path $reportPath) "tempworktree=$case stub must write report.json"
            if (Test-Path $reportPath) {
                $report = Get-Content $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
                Assert-Equal ([string]$case) ([string]$report.temp_worktree) "backend temp_worktree must equal the wrapper switch ($case)"
                Assert-Equal 'True' ([string]$report.force) "backend must still receive -Force (tempworktree=$case)"
            }
        } finally {
            Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
            Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

# =========================================================================
if ($Only -eq 'base-commit-forwarded' -or $Only -eq 'all') {
    Write-Host "--- base-commit-forwarded ---"
    # The backend upload guard (v2.22.0+) needs the commit the upload was edited from.
    # The wrapper must pass the origin/<branch> tip it just fetched (and proved an
    # ancestor of HEAD) as -BaseCommit, so the backend can refuse a file that upstream
    # changed after that commit even though -Force is set.
    $fx = New-BareFixture
    $capDir = Join-Path $fx.tmp 'capture'
    try {
        Push-Location $fx.clone
        try {
            git config core.autocrlf false
            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v4`n", [Text.UTF8Encoding]::new($false))
            git add -A
            git commit -q -m "local ahead: base-commit case"
            $expectedBase = (git rev-parse origin/master).Trim()
        } finally { Pop-Location }
        $env:GSUA_STUB_CAPTURE_DIR = $capDir
        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
        Assert-Equal 0 $res.exit_code "base-commit invocation must succeed"
        $reportPath = Join-Path $capDir 'report.json'
        Assert-True (Test-Path $reportPath) "stub must write report.json"
        if (Test-Path $reportPath) {
            $report = Get-Content $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
            Assert-True ([string]$report.base_commit -match '^[0-9a-f]{40}$') "backend must receive a 40-hex -BaseCommit (stub saw [$($report.base_commit)])"
            Assert-Equal $expectedBase ([string]$report.base_commit) "-BaseCommit must be the fetched origin/master tip"
        }
    } finally {
        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# =========================================================================
if ($Only -eq 'commit-body-forwarded' -or $Only -eq 'all') {
    Write-Host "--- commit-body-forwarded ---"
    # v1.12.0: the upload commit message carries the full message (body and Co-Authored-By trailer) of every
    # local commit in origin/<branch>..HEAD, not only the subjects.
    $fx = New-BareFixture
    $capDir = Join-Path $fx.tmp 'capture'
    try {
        Push-Location $fx.clone
        try {
            git config core.autocrlf false
            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v5`n", [Text.UTF8Encoding]::new($false))
            git add -A
            $msgTmp = Join-Path $fx.tmp 'commit-msg.txt'
            [IO.File]::WriteAllText($msgTmp, "local ahead: body case`n`nbody line alpha`nbody line beta`n`nCo-Authored-By: Tester <t@t.invalid>`n", [Text.UTF8Encoding]::new($false))
            Invoke-GitQuiet @('commit', '-q', '-F', $msgTmp)
        } finally { Pop-Location }
        $env:GSUA_STUB_CAPTURE_DIR = $capDir
        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
        Assert-Equal 0 $res.exit_code "commit-body invocation must succeed"
        $reportPath = Join-Path $capDir 'report.json'
        Assert-True (Test-Path $reportPath) "stub must write report.json"
        if (Test-Path $reportPath) {
            $report = Get-Content $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
            $mt = [string]$report.message_text
            Assert-True ($mt -like 'sync: upload * file(s), delete * file(s) from fixture-repo (master)*') "first line must keep the sync: form (saw [$mt])"
            Assert-True ($mt -like '*local ahead: body case*') "message must carry the commit subject"
            Assert-True ($mt -like '*body line alpha*body line beta*') "message must carry the commit body"
            Assert-True ($mt -like '*Co-Authored-By: Tester <t@t.invalid>*') "message must carry the Co-Authored-By trailer"
        }
    } finally {
        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# =========================================================================
if ($Only -eq 'msys-remoteroot-restored' -or $Only -eq 'all') {
    Write-Host "--- msys-remoteroot-restored ---"
    # v1.12.0: a Git-Bash-rewritten -RemoteRoot (install root + /home/...) is restored, so the backend gets the
    # POSIX path, is called once, and the NAS leg is not skipped.
    $fx = New-BareFixture
    $capDir = Join-Path $fx.tmp 'capture'
    try {
        Push-Location $fx.clone
        try {
            git config core.autocrlf false
            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v6`n", [Text.UTF8Encoding]::new($false))
            git add -A
            git commit -q -m "local ahead: msys root case"
        } finally { Pop-Location }
        $env:GSUA_STUB_CAPTURE_DIR = $capDir
        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath -RemoteRoot 'C:/Program Files/Git/home/jenkins/fixture'
        Assert-Equal 0 $res.exit_code "msys-root invocation must succeed"
        $reportPath = Join-Path $capDir 'report.json'
        Assert-True (Test-Path $reportPath) "stub must write report.json"
        if (Test-Path $reportPath) {
            $report = Get-Content $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
            Assert-Equal '/home/jenkins/fixture' ([string]$report.remote_root) "backend must receive the restored POSIX remote_root"
            $invPath = Join-Path $capDir 'invocations.log'
            $invCount = if (Test-Path $invPath) { @(Get-Content $invPath).Count } else { 0 }
            Assert-Equal 1 $invCount "backend must be called exactly once"
        }
    } finally {
        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# =========================================================================
if ($Only -eq 'diverged-refused' -or $Only -eq 'all') {
    Write-Host "--- diverged-refused ---"
    # Because the backend is always called with -Force, the baseline guard no
    # longer protects against uploading old content over NAS-only changes.
    # v1.4.0: a diverged clone is rebased onto origin/<branch> when that is clean (see diverged-rebase-publish); what stays refused, with
    # nothing uploaded and HEAD where it was: (a) the rebase conflicts (aborted), (b) the working tree is dirty (not rebased at all).
    $fx = New-BareFixture
    $capDir = Join-Path $fx.tmp 'capture'
    try {
        # A second writer advances the NAS branch with a commit that edits keep.txt, which the clone edits too: the rebase conflicts.
        Push-Location $fx.seed
        try {
            [IO.File]::WriteAllText((Join-Path $fx.seed 'keep.txt'), "keep-nas`n", [Text.UTF8Encoding]::new($false))
            git add -A
            git commit -q -m "nas-side commit the clone does not have"
            Invoke-GitQuiet @('push', '-q', 'origin', 'HEAD:master')
        } finally { Pop-Location }

        $headBefore = ''
        Push-Location $fx.clone
        try {
            git config core.autocrlf false
            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v2`n", [Text.UTF8Encoding]::new($false))
            git add -A
            git commit -q -m "local ahead: diverged from origin"
            $headBefore = (& git rev-parse HEAD | Select-Object -Last 1)
        } finally { Pop-Location }

        $env:GSUA_STUB_CAPTURE_DIR = $capDir
        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
        Write-Host $res.out
        Assert-True ($res.exit_code -ne 0) "diverged upload with a rebase conflict must exit non-zero"
        Assert-True ($res.out -match '(?i)diverge') "output must say the branch has diverged -- actual: $($res.out)"
        Assert-True ($res.out -match '(?i)rebas') "output must say the rebase conflicted -- actual: $($res.out)"
        Assert-True ($res.out -match '(?i)merge') "output must tell the caller to merge first -- actual: $($res.out)"
        Assert-True (-not (Test-Path (Join-Path $capDir 'invocations.log'))) "backend must NOT be invoked when the rebase conflicted"
        Push-Location $fx.clone
        try {
            Assert-Equal $headBefore ((& git rev-parse HEAD | Select-Object -Last 1)) "HEAD must be unchanged after the aborted rebase"
            $st = @(& git status --porcelain | Where-Object { $_ -ne '' })
            Assert-True ($st.Count -eq 0) "working tree must be clean after the aborted rebase -- $($st -join ',')"
            Assert-True (-not (Test-Path (Join-Path $fx.clone '.git\rebase-merge')) -and -not (Test-Path (Join-Path $fx.clone '.git\rebase-apply'))) "no rebase may be left in progress"
        } finally { Pop-Location }
    } finally {
        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
    }

    # (b) dirty working tree: a clean-looking rebase is still not attempted
    $fx = New-BareFixture
    $capDir = Join-Path $fx.tmp 'capture'
    try {
        Push-Location $fx.seed
        try {
            [IO.File]::WriteAllText((Join-Path $fx.seed 'nas-only.txt'), "nas-only`n", [Text.UTF8Encoding]::new($false))
            git add -A
            git commit -q -m "nas-side commit the clone does not have"
            Invoke-GitQuiet @('push', '-q', 'origin', 'HEAD:master')
        } finally { Pop-Location }
        $headBefore = ''
        Push-Location $fx.clone
        try {
            git config core.autocrlf false
            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v2`n", [Text.UTF8Encoding]::new($false))
            git add -A
            git commit -q -m "local ahead: diverged from origin"
            $headBefore = (& git rev-parse HEAD | Select-Object -Last 1)
            Add-Content -Path (Join-Path $fx.clone 'gone.txt') -Value 'uncommitted-edit' -Encoding ASCII
        } finally { Pop-Location }
        $env:GSUA_STUB_CAPTURE_DIR = $capDir
        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
        Write-Host $res.out
        Assert-True ($res.exit_code -ne 0) "diverged upload with a dirty working tree must exit non-zero"
        Assert-True ($res.out -match '(?i)diverge') "output must say the branch has diverged -- actual: $($res.out)"
        Assert-True ($res.out -match 'gone\.txt') "output must list the dirty file -- actual: $($res.out)"
        Assert-True (-not (Test-Path (Join-Path $capDir 'invocations.log'))) "backend must NOT be invoked when the diverged clone is dirty"
        Push-Location $fx.clone
        try {
            Assert-Equal $headBefore ((& git rev-parse HEAD | Select-Object -Last 1)) "HEAD must be unchanged"
            $bk = @(& git branch --list 'backup/*' | Where-Object { $_ -ne '' })
            Assert-True ($bk.Count -eq 0) "no backup branch may be created when nothing is rebased -- $($bk -join ',')"
            Assert-True ((Get-Content (Join-Path $fx.clone 'gone.txt') -Raw) -match 'uncommitted-edit') "the uncommitted edit must still be there"
        } finally { Pop-Location }
    } finally {
        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# =========================================================================
if ($Only -eq 'main-tree-lags-upstream-refused' -or $Only -eq 'all') {
    Write-Host "--- main-tree-lags-upstream-refused ---"
    # v1.3.9: origin/<branch> is only the NAS main tree's copy of upstream. When the real upstream tip (the NAS leg's upstream_sha)
    # is a different commit, the upload base is stale: refuse with MAIN TREE LAGS UPSTREAM and the merge-ff remedy, before any upload.
    $fx = New-BareFixture
    $capDir = Join-Path $fx.tmp 'capture'
    try {
        Push-Location $fx.clone
        try {
            git config core.autocrlf false
            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v2`n", [Text.UTF8Encoding]::new($false))
            git add -A
            git commit -q -m "local ahead: fast-forward range, main tree lags upstream"
        } finally { Pop-Location }

        $env:GSUA_STUB_CAPTURE_DIR = $capDir
        $env:GSUA_STUB_UPSTREAM_OVERRIDE = ('c' * 40)
        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
        Write-Host $res.out
        Assert-True ($res.exit_code -ne 0) "an upload from a base behind the real upstream tip must exit non-zero"
        Assert-True ($res.out -match 'MAIN TREE LAGS UPSTREAM') "output must carry the marker MAIN TREE LAGS UPSTREAM -- actual: $($res.out)"
        Assert-True ($res.out -match 'merge-ff -BranchName origin/master') "output must name the merge-ff remedy -- actual: $($res.out)"
        Assert-True (-not (Test-Path (Join-Path $capDir 'invocations.log'))) "the upload must NOT be dispatched when the base is behind the real upstream tip"

        # control: the same clone with the real tip equal to the base uploads normally
        Remove-Item Env:\GSUA_STUB_UPSTREAM_OVERRIDE -ErrorAction SilentlyContinue
        $res2 = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
        Assert-True ($res2.exit_code -eq 0) "control: with the base equal to the real tip the upload must succeed -- actual: $($res2.out)"
        Assert-True (Test-Path (Join-Path $capDir 'invocations.log')) "control: the upload must be dispatched"
    } finally {
        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
        Remove-Item Env:\GSUA_STUB_UPSTREAM_OVERRIDE -ErrorAction SilentlyContinue
        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# =========================================================================
if ($Only -eq 'fetch-failed-refused' -or $Only -eq 'all') {
    Write-Host "--- fetch-failed-refused ---"
    # The ancestor check reads the local origin/<branch> ref. If the pre-upload
    # fetch fails, that ref may be stale (the NAS may hold newer commits), so a
    # forced upload could overwrite NAS-side changes. The action must refuse
    # before any backend call instead of checking against a stale ref.
    $fx = New-BareFixture
    $capDir = Join-Path $fx.tmp 'capture'
    try {
        Push-Location $fx.clone
        try {
            git config core.autocrlf false
            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v2`n", [Text.UTF8Encoding]::new($false))
            git add -A
            git commit -q -m "local ahead: fast-forward range, origin unreachable"
            # Point origin at a path that does not exist: fetch fails, the
            # remote-tracking ref origin/master stays (stale but an ancestor).
            Invoke-GitQuiet @('remote', 'set-url', 'origin', (Join-Path $fx.tmp 'does-not-exist.git'))
        } finally { Pop-Location }

        $env:GSUA_STUB_CAPTURE_DIR = $capDir
        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
        Write-Host $res.out
        Assert-True ($res.exit_code -ne 0) "upload must exit non-zero when the origin fetch fails"
        Assert-True ($res.out -match '(?i)fetch') "output must name the fetch failure -- actual: $($res.out)"
        Assert-True (-not (Test-Path (Join-Path $capDir 'invocations.log'))) "backend must NOT be invoked when the origin fetch failed"
    } finally {
        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# =========================================================================
if ($Only -eq 'local-align-after-success' -or $Only -eq 'all') {
    Write-Host "--- local-align-after-success ---"
    $fx = New-BareFixture
    $capDir = Join-Path $fx.tmp 'capture'
    try {
        $preSyncHead = ''
        Push-Location $fx.clone
        try {
            git config core.autocrlf false
            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v2`n", [Text.UTF8Encoding]::new($false))
            git add -A
            git commit -q -m "local ahead: align test"
            $preSyncHead = (& git rev-parse HEAD | Select-Object -Last 1)
        } finally { Pop-Location }

        $env:GSUA_STUB_CAPTURE_DIR = $capDir
        $env:GSUA_STUB_PUSH_SOURCE = $fx.clone
        $env:GSUA_STUB_PUSH_TARGET = $fx.nas
        $env:GSUA_STUB_PUSH_BRANCH = 'master'
        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
        Write-Host $res.out
        Assert-Equal 0 $res.exit_code "git-sync-upload-ahead invocation must succeed"

        Push-Location $fx.clone
        try {
            $branches = @(& git branch --list 'backup/pre-sync-*' | ForEach-Object { $_.Trim(' *') })
            Assert-True ($branches.Count -eq 0) "no backup/pre-sync-<ts> branch may be created when only the clone's own commits are uploaded, found $($branches.Count): $($branches -join ', ')"
            $nasTip = (& git --git-dir (Join-Path $fx.nas '') rev-parse master | Select-Object -Last 1)
            $newHead = (& git rev-parse HEAD | Select-Object -Last 1)
            Assert-Equal $nasTip $newHead "local HEAD must be aligned onto origin/master (the now-updated NAS tip) after a successful upload"

            $statusLines = @(& git status --porcelain | Where-Object { $_ -ne '' })
            Assert-True ($statusLines.Count -eq 0) "working tree must be clean after local-align"
        } finally { Pop-Location }
    } finally {
        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR, Env:\GSUA_STUB_PUSH_SOURCE, Env:\GSUA_STUB_PUSH_TARGET, Env:\GSUA_STUB_PUSH_BRANCH -ErrorAction SilentlyContinue
        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# =========================================================================
if ($Only -eq 'dirty-worktree-aborts' -or $Only -eq 'all') {
    Write-Host "--- dirty-worktree-aborts ---"
    $fx = New-BareFixture
    $capDir = Join-Path $fx.tmp 'capture'
    try {
        $preSyncHead = ''
        Push-Location $fx.clone
        try {
            git config core.autocrlf false
            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v2`n", [Text.UTF8Encoding]::new($false))
            git add -A
            git commit -q -m "local ahead: dirty test"
            $preSyncHead = (& git rev-parse HEAD | Select-Object -Last 1)
            # Simulate a concurrent uncommitted edit that is still present when
            # the action reaches its post-upload local-align step.
            Add-Content -Path (Join-Path $fx.clone 'keep.txt') -Value 'uncommitted-concurrent-edit' -Encoding ASCII
        } finally { Pop-Location }

        $env:GSUA_STUB_CAPTURE_DIR = $capDir
        $env:GSUA_STUB_PUSH_SOURCE = $fx.clone
        $env:GSUA_STUB_PUSH_TARGET = $fx.nas
        $env:GSUA_STUB_PUSH_BRANCH = 'master'
        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
        Write-Host $res.out

        Assert-True ($res.out -match 'dirty') "output must report the dirty-worktree condition -- actual: $($res.out)"
        Assert-True ($res.out -match (([regex]::Escape('keep.txt')))) "output must list the dirty file keep.txt"
        Assert-True ($res.out -match '"verified"\s*:\s*true') "dirty-worktree result must carry verified:true (the upload was verified before the local check) -- actual: $($res.out)"
        Assert-True ($res.out -match '"published_sha"\s*:\s*"[0-9a-f]{7,40}"') "dirty-worktree result must carry published_sha -- actual: $($res.out)"
        Assert-True ($res.out -match '"local_aligned"\s*:\s*false') "dirty-worktree result must say local_aligned:false -- actual: $($res.out)"

        Push-Location $fx.clone
        try {
            $branches = @(& git branch --list 'backup/pre-sync-*' | ForEach-Object { $_.Trim(' *') })
            Assert-True ($branches.Count -eq 0) "no backup/pre-sync-<ts> branch may be created when the working tree is dirty, found $($branches.Count)"
            $headNow = (& git rev-parse HEAD | Select-Object -Last 1)
            Assert-Equal $preSyncHead $headNow "HEAD must be untouched (no checkout -B) when the working tree is dirty"
            $statusLines = @(& git status --porcelain | Where-Object { $_ -ne '' })
            Assert-True ($statusLines.Count -gt 0) "the uncommitted edit must still be present (never force-overwritten)"
        } finally { Pop-Location }
    } finally {
        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR, Env:\GSUA_STUB_PUSH_SOURCE, Env:\GSUA_STUB_PUSH_TARGET, Env:\GSUA_STUB_PUSH_BRANCH -ErrorAction SilentlyContinue
        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# =========================================================================
if ($Only -eq 'stale-stat-not-dirty' -or $Only -eq 'all') {
    Write-Host "--- stale-stat-not-dirty ---"
    $fx = New-BareFixture
    $capDir = Join-Path $fx.tmp 'capture'
    try {
        Push-Location $fx.clone
        try {
            git config core.autocrlf false
            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v3`n", [Text.UTF8Encoding]::new($false))
            git add -A
            git commit -q -m "local ahead: stale stat test"
            # content unchanged, only the mtime moves: the index stat is stale until it is refreshed
            (Get-Item (Join-Path $fx.clone 'keep.txt')).LastWriteTime = (Get-Date).AddMinutes(-7)
        } finally { Pop-Location }

        $env:GSUA_STUB_CAPTURE_DIR = $capDir
        $env:GSUA_STUB_PUSH_SOURCE = $fx.clone
        $env:GSUA_STUB_PUSH_TARGET = $fx.nas
        $env:GSUA_STUB_PUSH_BRANCH = 'master'
        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
        Write-Host $res.out

        Assert-True ($res.out -notmatch 'dirty-worktree') "a stale index stat must not be reported as dirty-worktree -- actual: $($res.out)"
        Assert-True ($res.out -match '"verified"\s*:\s*true') "result must carry verified:true -- actual: $($res.out)"
        Push-Location $fx.clone
        try {
            $nasTip = (& git --git-dir (Join-Path $fx.nas '') rev-parse master | Select-Object -Last 1)
            $newHead = (& git rev-parse HEAD | Select-Object -Last 1)
            Assert-Equal $nasTip $newHead "local HEAD must be aligned onto the NAS tip"
            $statusLines = @(& git status --porcelain | Where-Object { $_ -ne '' })
            Assert-True ($statusLines.Count -eq 0) "working tree must be clean after local-align"
        } finally { Pop-Location }
    } finally {
        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR, Env:\GSUA_STUB_PUSH_SOURCE, Env:\GSUA_STUB_PUSH_TARGET, Env:\GSUA_STUB_PUSH_BRANCH -ErrorAction SilentlyContinue
        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# =========================================================================
# v1.4.0 publish-chain cases. Topology: upstream.git (true upstream) <- nas.git (the NAS main tree, the clone's origin) <- clone.
# The stub backend is tests/fixtures/stub-backend-chain.ps1 (nas-rev-sync / merge-ff / sync-upload-ahead / verify-published against the two bare repos).

function New-ChainFixture {
    $tmp = New-TempDir
    $up = Join-Path $tmp 'upstream.git'
    $nas = Join-Path $tmp 'nas.git'
    $seed = Join-Path $tmp 'seed'
    $clone = Join-Path $tmp 'clone'
    Invoke-GitQuiet @('init', '-q', '--bare', $up)
    Invoke-GitQuiet @('init', '-q', '-b', 'master', $seed)
    Push-Location $seed
    try {
        git config core.autocrlf false
        git config user.email test@example.com
        git config user.name test
        [IO.File]::WriteAllText((Join-Path $seed 'keep.txt'), "keep`n", [Text.UTF8Encoding]::new($false))
        [IO.File]::WriteAllText((Join-Path $seed 'gone.txt'), "gone`n", [Text.UTF8Encoding]::new($false))
        git add -A
        git commit -q -m init
        git remote add origin $up
        Invoke-GitQuiet @('push', '-q', 'origin', 'HEAD:master')
    } finally { Pop-Location }
    Invoke-GitQuiet @('clone', '-q', '--bare', $up, $nas)
    Invoke-GitQuiet @('clone', '-q', $nas, $clone)
    Push-Location $clone
    try {
        git config user.email test@example.com
        git config user.name test
        git config core.autocrlf false
        Invoke-GitQuiet @('checkout', '-q', '-B', 'master')
        Invoke-GitQuiet @('checkout', '-f', 'HEAD', '--', '.')
    } finally { Pop-Location }
    return [ordered]@{ tmp = $tmp; up = $up; nas = $nas; seed = $seed; clone = $clone }
}

function Add-UpstreamCommit {
    # A peer publishes straight to upstream: the NAS main tree (nas.git) does not move, so it lags.
    param($Fx, [string]$File, [string]$Text)
    Push-Location $Fx.seed
    try {
        [IO.File]::WriteAllText((Join-Path $Fx.seed $File), $Text, [Text.UTF8Encoding]::new($false))
        git add -A
        git commit -q -m "peer: $File"
        Invoke-GitQuiet @('push', '-q', 'origin', 'HEAD:master')
    } finally { Pop-Location }
}

function Add-LocalCommit {
    param($Fx, [string]$File, [string]$Text, [string]$Message = 'local ahead')
    Push-Location $Fx.clone
    try {
        [IO.File]::WriteAllText((Join-Path $Fx.clone $File), $Text, [Text.UTF8Encoding]::new($false))
        git add -A
        git commit -q -m $Message
    } finally { Pop-Location }
}

function Get-GitOut {
    param([string]$Repo, [string[]]$GitArgs)
    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { $o = & git -C $Repo @GitArgs 2>$null } finally { $ErrorActionPreference = $prevEAP }
    return (@($o) -join "`n").Trim()
}

function New-ChainConfig {
    param($Fx)
    $stubSrc = Join-Path $PSScriptRoot 'fixtures\stub-backend-chain.ps1'
    $stubPath = Join-Path $Fx.tmp 'stub-backend-chain.ps1'
    Copy-Item -LiteralPath $stubSrc -Destination $stubPath -Force
    $cfg = [ordered]@{
        remoteHost = 'stub-host'; port = 1; sshUser = 'stub'; sshKey = 'stub-key'; remoteRoot = '/stub/root'
        remoteSkillsPrefix = '03-skills'; localSkillsDir = $Fx.tmp; synologyGitBackendPath = $stubPath; skillsManagerPath = $stubPath
    }
    $cfgPath = Join-Path $Fx.tmp 'config.json'
    [IO.File]::WriteAllText($cfgPath, ($cfg | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
    return $cfgPath
}

function Invoke-ChainWrapper {
    # Runs the wrapper against the chain fixture. Returns out, exit_code, json (the last JSON line of the output, or $null) and the
    # stub's actions.log lines (one per backend call).
    param($Fx, [string]$ConfigPath, [switch]$TempWorktree, [hashtable]$StubEnv = @{})
    $capDir = Join-Path $Fx.tmp 'capture'
    $names = @('GSUA_STUB_NAS_GIT', 'GSUA_STUB_UPSTREAM_GIT', 'GSUA_STUB_CAPTURE_DIR') + @($StubEnv.Keys)
    $saved = @{}
    foreach ($n in $names) { $saved[$n] = [Environment]::GetEnvironmentVariable($n) }
    [Environment]::SetEnvironmentVariable('GSUA_STUB_NAS_GIT', $Fx.nas)
    [Environment]::SetEnvironmentVariable('GSUA_STUB_UPSTREAM_GIT', $Fx.up)
    [Environment]::SetEnvironmentVariable('GSUA_STUB_CAPTURE_DIR', $capDir)
    foreach ($k in $StubEnv.Keys) { [Environment]::SetEnvironmentVariable($k, [string]$StubEnv[$k]) }
    $cmdArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $scriptPath, '-Action', 'git-sync-upload-ahead', '-RepoName', 'fixture-repo',
                 '-ClonePath', $Fx.clone, '-RemoteRoot', '/stub/root', '-Branch', 'master', '-ConfigPath', $ConfigPath)
    if ($TempWorktree) { $cmdArgs += '-TempWorktree' }
    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { $out = @(& powershell.exe @cmdArgs 2>&1); $code = $LASTEXITCODE } finally {
        $ErrorActionPreference = $prevEAP
        foreach ($n in $names) { [Environment]::SetEnvironmentVariable($n, $saved[$n]) }
    }
    $lines = @($out | ForEach-Object { "$_" })
    $json = $null
    foreach ($l in $lines) { if ($l.TrimStart().StartsWith('{')) { try { $json = $l | ConvertFrom-Json } catch { } } }
    $actions = @()
    $logPath = Join-Path $capDir 'actions.log'
    if (Test-Path $logPath) { $actions = @(Get-Content -LiteralPath $logPath) }
    $notes = @()
    $notesPath = Join-Path $capDir 'notes.log'
    if (Test-Path $notesPath) { $notes = @(Get-Content -LiteralPath $notesPath) }
    return [ordered]@{ out = ($lines -join "`n"); exit_code = $code; json = $json; actions = $actions; notes = $notes }
}

function Get-ActionIndex {
    param($Actions, [string]$Name)
    for ($i = 0; $i -lt $Actions.Count; $i++) { if ($Actions[$i] -like "$Name|*") { return $i } }
    return -1
}

# =========================================================================
if ($Only -eq 'lagging-main-tree-merge-ff' -or $Only -eq 'all') {
    Write-Host "--- lagging-main-tree-merge-ff ---"
    # The NAS main tree lags upstream (a peer published straight to upstream). The clone already holds the upstream tip locally, so its
    # own commit is a pure fast-forward range once the main tree is caught up. The wrapper must run merge-ff -BranchName origin/<branch>
    # itself before the upload, and upload with -BaseCommit equal to the real upstream tip.
    $fx = New-ChainFixture
    try {
        Add-UpstreamCommit -Fx $fx -File 'peer.txt' -Text "peer`n"
        Invoke-GitQuiet @('-C', $fx.clone, 'fetch', '-q', $fx.up, 'master')
        Invoke-GitQuiet @('-C', $fx.clone, 'merge', '-q', '--ff-only', 'FETCH_HEAD')
        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
        $upTipBefore = Get-GitOut $fx.up @('rev-parse', 'master')
        $cfg = New-ChainConfig -Fx $fx
        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg
        Write-Host $r.out
        Assert-Equal 0 $r.exit_code "lagging main tree: the wrapper must finish by itself -- output: $($r.out)"
        Assert-True ($null -ne $r.json -and $r.json.ok -eq $true) "lagging main tree: result must be ok:true -- output: $($r.out)"
        $iFf = Get-ActionIndex $r.actions 'merge-ff'
        $iUp = Get-ActionIndex $r.actions 'sync-upload-ahead'
        Assert-True ($iFf -ge 0) "lagging main tree: the wrapper must call the backend merge-ff -- actions: $($r.actions -join ' ; ')"
        Assert-True ($iUp -ge 0 -and $iFf -ge 0 -and $iFf -lt $iUp) "lagging main tree: merge-ff must run before the upload -- actions: $($r.actions -join ' ; ')"
        if ($iFf -ge 0) { Assert-True ($r.actions[$iFf] -match '\|branch=origin/master\|') "merge-ff must be called with -BranchName origin/master -- $($r.actions[$iFf])" }
        if ($iUp -ge 0) { Assert-True ($r.actions[$iUp] -match "base=$upTipBefore\|") "the upload base must be the real upstream tip $upTipBefore -- $($r.actions[$iUp])" }
        if ($r.json) { Assert-True (@($r.json.uploaded).Count -eq 1 -and @($r.json.uploaded)[0] -eq 'keep.txt') "only the local commit's file is uploaded -- uploaded: $(@($r.json.uploaded) -join ',')" }
    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
}

# =========================================================================
if ($Only -eq 'diverged-rebase-publish' -or $Only -eq 'all') {
    Write-Host "--- diverged-rebase-publish ---"
    # origin/<branch> (the main tree, in sync with upstream) holds a commit the clone lacks while the clone holds its own: diverged.
    # Clean working tree: the wrapper backs up, rebases the local commit onto origin/<branch>, uploads only its own files and ends aligned.
    $fx = New-ChainFixture
    try {
        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
        Add-UpstreamCommit -Fx $fx -File 'peer.txt' -Text "peer`n"
        Invoke-GitQuiet @('--git-dir', $fx.nas, 'fetch', '-q', $fx.up, 'refs/heads/master:refs/heads/master')
        $cfg = New-ChainConfig -Fx $fx
        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg
        Write-Host $r.out
        Assert-Equal 0 $r.exit_code "diverged clone: the wrapper must finish by itself -- output: $($r.out)"
        Assert-True ($null -ne $r.json -and $r.json.ok -eq $true) "diverged clone: result must be ok:true -- output: $($r.out)"
        $backups = @((Get-GitOut $fx.clone @('branch', '--list', 'backup/pre-rebase-*')) -split "`n" | Where-Object { $_.Trim() })
        Assert-True ($backups.Count -eq 0) "no backup/pre-rebase-* branch may be created by the rebase"
        if ($r.json) {
            Assert-True (@($r.json.uploaded).Count -eq 1 -and @($r.json.uploaded)[0] -eq 'keep.txt') "only the local commit's file is uploaded, not the peer's -- uploaded: $(@($r.json.uploaded) -join ',')"
            $upTip = Get-GitOut $fx.up @('rev-parse', 'master')
            Assert-Equal $upTip $r.json.head_sha "head_sha must be the new upstream tip"
            Assert-Equal $upTip (Get-GitOut $fx.clone @('rev-parse', 'HEAD')) "local HEAD must be the new upstream tip"
            Assert-Equal "keep-v2" (Get-GitOut $fx.up @('show', 'master:keep.txt')) "upstream must hold the local commit's keep.txt"
            Assert-Equal "peer" (Get-GitOut $fx.up @('show', 'master:peer.txt')) "upstream must still hold the peer's peer.txt"
        }
    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
}

# =========================================================================
if ($Only -eq 'align-to-published-tip' -or $Only -eq 'all') {
    Write-Host "--- align-to-published-tip ---"
    # -TempWorktree publishes to upstream only; the NAS main tree then lags and origin/<branch> is the pre-publish tip. The wrapper must
    # catch the main tree up (merge-ff), verify the published commit on upstream (verify-published -Commit), align the local clone onto
    # it and report head_sha = the new upstream tip -- never the lagging origin.
    $fx = New-ChainFixture
    try {
        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
        $oldTip = Get-GitOut $fx.up @('rev-parse', 'master')
        $cfg = New-ChainConfig -Fx $fx
        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg -TempWorktree
        Write-Host $r.out
        Assert-Equal 0 $r.exit_code "align: the wrapper must finish by itself -- output: $($r.out)"
        Assert-True ($null -ne $r.json -and $r.json.ok -eq $true) "align: result must be ok:true -- output: $($r.out)"
        $upTip = Get-GitOut $fx.up @('rev-parse', 'master')
        Assert-True ($upTip -ne $oldTip) "the upload must have moved upstream"
        $iUp = Get-ActionIndex $r.actions 'sync-upload-ahead'
        $iFf = Get-ActionIndex $r.actions 'merge-ff'
        $iVp = Get-ActionIndex $r.actions 'verify-published'
        Assert-True ($iUp -ge 0 -and $iFf -gt $iUp -and $iVp -gt $iFf) "order must be sync-upload-ahead, merge-ff, verify-published -- actions: $($r.actions -join ' ; ')"
        if ($iVp -ge 0) { Assert-True ($r.actions[$iVp] -match "commit=$upTip\|") "verify-published must be called with -Commit <published sha> -- $($r.actions[$iVp])" }
        Assert-Equal $upTip (Get-GitOut $fx.clone @('rev-parse', 'HEAD')) "local HEAD must be the new upstream tip"
        Assert-Equal $upTip (Get-GitOut $fx.clone @('rev-parse', 'origin/master')) "origin/master must be the new upstream tip"
        if ($r.json) {
            Assert-Equal $upTip $r.json.head_sha "head_sha must be the new upstream tip, not the lagging origin ($oldTip)"
            Assert-Equal $upTip $r.json.upstream_tip "upstream_tip must be the new upstream tip"
            Assert-Equal $upTip $r.json.published_sha "published_sha must be the published commit"
            Assert-True ($r.json.verified -eq $true) "verified must be true"
        }
    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
}

# =========================================================================
if ($Only -eq 'unpublished-local-commit-kept' -or $Only -eq 'all') {
    Write-Host "--- unpublished-local-commit-kept ---"
    # Another session commits in the same clone while the upload runs. Aligning would drop that commit; the wrapper must refuse to align,
    # list its sha and leave HEAD where it is.
    $fx = New-ChainFixture
    try {
        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
        $cfg = New-ChainConfig -Fx $fx
        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg -TempWorktree -StubEnv @{ GSUA_STUB_COMMIT_CLONE = $fx.clone }
        Write-Host $r.out
        $peerSha = Get-GitOut $fx.clone @('rev-parse', 'HEAD')
        Assert-True ((Get-GitOut $fx.clone @('log', '-1', '--format=%s')) -match 'peer commit made while the upload ran') "fixture: the stub must have made the extra commit"
        Assert-True ($null -ne $r.json -and $r.json.ok -eq $false) "result must be ok:false -- output: $($r.out)"
        if ($r.json) {
            Assert-Equal 'unpublished-local-commits' $r.json.reason "reason"
            Assert-True (@($r.json.unpublished_commits) -contains $peerSha) "the extra commit $peerSha must be listed -- $(@($r.json.unpublished_commits) -join ',')"
        }
        Assert-Equal $peerSha (Get-GitOut $fx.clone @('rev-parse', 'HEAD')) "local HEAD must be unchanged (no checkout -B)"
        $backups = @((Get-GitOut $fx.clone @('branch', '--list', 'backup/pre-sync-*')) -split "`n" | Where-Object { $_.Trim() })
        Assert-True ($backups.Count -eq 0) "no backup/pre-sync-* branch may be created when the alignment is refused"
    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
}

# =========================================================================
if ($Only -eq 'merge-ff-refused-stops' -or $Only -eq 'all') {
    Write-Host "--- merge-ff-refused-stops ---"
    # The backend refuses merge-ff (another session's uncommitted tracked files on the NAS main tree). The wrapper must not reset, stash or
    # clean anything: before the upload it stops without uploading; after the upload it reports ok:false main-tree-not-fast-forwarded.
    $fx = New-ChainFixture
    try {
        Add-UpstreamCommit -Fx $fx -File 'peer.txt' -Text "peer`n"
        Invoke-GitQuiet @('-C', $fx.clone, 'fetch', '-q', $fx.up, 'master')
        Invoke-GitQuiet @('-C', $fx.clone, 'merge', '-q', '--ff-only', 'FETCH_HEAD')
        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
        $headBefore = Get-GitOut $fx.clone @('rev-parse', 'HEAD')
        $cfg = New-ChainConfig -Fx $fx
        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg -StubEnv @{ GSUA_STUB_MERGEFF_FAIL = '1' }
        Write-Host $r.out
        Assert-True ($r.exit_code -ne 0) "pre-upload refusal must exit non-zero"
        Assert-True ($r.out -match 'MAIN TREE LAGS UPSTREAM') "pre-upload refusal must name MAIN TREE LAGS UPSTREAM -- $($r.out)"
        Assert-True ($r.out -match 'refused') "pre-upload refusal must carry the backend's refusal text -- $($r.out)"
        Assert-True ((Get-ActionIndex $r.actions 'sync-upload-ahead') -lt 0) "nothing may be uploaded when merge-ff was refused -- actions: $($r.actions -join ' ; ')"
        Assert-Equal $headBefore (Get-GitOut $fx.clone @('rev-parse', 'HEAD')) "pre-upload refusal: local HEAD must be unchanged"
    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }

    $fx = New-ChainFixture
    try {
        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
        $headBefore = Get-GitOut $fx.clone @('rev-parse', 'HEAD')
        $cfg = New-ChainConfig -Fx $fx
        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg -TempWorktree -StubEnv @{ GSUA_STUB_MERGEFF_FAIL = '1' }
        Write-Host $r.out
        Assert-True ((Get-ActionIndex $r.actions 'sync-upload-ahead') -ge 0) "post-upload case: the upload itself must have run"
        Assert-True ($null -ne $r.json -and $r.json.ok -eq $false) "post-upload refusal: result must be ok:false -- $($r.out)"
        if ($r.json) { Assert-Equal 'main-tree-not-fast-forwarded' $r.json.reason "post-upload refusal reason" }
        Assert-Equal $headBefore (Get-GitOut $fx.clone @('rev-parse', 'HEAD')) "post-upload refusal: local HEAD must be unchanged"
        $backups = @((Get-GitOut $fx.clone @('branch', '--list', 'backup/pre-sync-*')) -split "`n" | Where-Object { $_.Trim() })
        Assert-True ($backups.Count -eq 0) "post-upload refusal: no backup/pre-sync-* branch may be created"
    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
}

# =========================================================================
if ($Only -eq 'failure-records-in-queue-sheet' -or $Only -eq 'all') {
    Write-Host "--- failure-records-in-queue-sheet ---"
    # v1.8.0: a failure the backend leaves no queue row for is recorded with record-note -Result FAIL:<CODE>, exactly once; the success
    # path records nothing; a record-note failure changes neither the result nor the exit code and shows a WARN.
    # (a) pre-check failure: merge-ff refused before the upload
    $fx = New-ChainFixture
    try {
        Add-UpstreamCommit -Fx $fx -File 'peer.txt' -Text "peer`n"
        Invoke-GitQuiet @('-C', $fx.clone, 'fetch', '-q', $fx.up, 'master')
        Invoke-GitQuiet @('-C', $fx.clone, 'merge', '-q', '--ff-only', 'FETCH_HEAD')
        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
        $cfg = New-ChainConfig -Fx $fx
        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg -StubEnv @{ GSUA_STUB_MERGEFF_FAIL = '1' }
        $recs = @($r.actions | Where-Object { $_ -like 'record-note|*' })
        Assert-True ($r.exit_code -ne 0) "precheck failure: exit code must stay non-zero"
        Assert-True ($recs.Count -eq 1) "precheck failure: record-note must be called exactly once -- actions: $($r.actions -join ' ; ')"
        if ($recs.Count -eq 1) { Assert-True ($recs[0] -match '\|result=FAIL:MAIN_TREE_NOT_FAST_FORWARDED$') "precheck failure: result must be FAIL:<CODE> -- $($recs[0])" }
        Assert-True ($r.notes.Count -eq 1 -and $r.notes[0] -match '^FAIL:MAIN_TREE_NOT_FAST_FORWARDED\t[^	]*precheck failed: [^	]*main-tree-not-fast-forwarded[^	]*\tbranch=master; head=[0-9a-f]{40}; origin_tip=[0-9a-f]{40}; published=; files=.*; reason: ') "precheck failure: Summary is the reason, Detail names branch, commits and files -- $($r.notes -join ' ; ')"
    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }

    # (b) post-upload alignment failure: merge-ff refused after the upload; JSON and exit code stay as before
    $fx = New-ChainFixture
    try {
        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
        $cfg = New-ChainConfig -Fx $fx
        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg -TempWorktree -StubEnv @{ GSUA_STUB_MERGEFF_FAIL = '1' }
        $recs = @($r.actions | Where-Object { $_ -like 'record-note|*' })
        Assert-True ($recs.Count -eq 1) "alignment failure: record-note must be called exactly once -- actions: $($r.actions -join ' ; ')"
        if ($recs.Count -eq 1) { Assert-True ($recs[0] -match '\|result=FAIL:MAIN_TREE_NOT_FAST_FORWARDED$') "alignment failure: result must be FAIL:<CODE> -- $($recs[0])" }
        Assert-True ($null -ne $r.json -and $r.json.ok -eq $false -and $r.json.reason -eq 'main-tree-not-fast-forwarded') "alignment failure: JSON unchanged -- $($r.out)"
        Assert-Equal 1 $r.exit_code "alignment failure: exit code unchanged (1)"
        Assert-True ($r.notes.Count -eq 1 -and $r.notes[0] -match '\tbranch=master; head=[0-9a-f]{40}; origin_tip=[0-9a-f]{40}; published=[0-9a-f]{40}; ') "alignment failure: Detail names branch, head, origin tip and the published sha -- $($r.notes -join ' ; ')"
    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }

    # (c) dirty worktree after the upload: recorded once, exit code stays 0
    $fx = New-ChainFixture
    try {
        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
        [IO.File]::WriteAllText((Join-Path $fx.clone 'dirty.txt'), "x`n")
        $cfg = New-ChainConfig -Fx $fx
        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg
        $recs = @($r.actions | Where-Object { $_ -like 'record-note|*' })
        Assert-True ($recs.Count -eq 1) "dirty worktree: record-note must be called exactly once -- actions: $($r.actions -join ' ; ')"
        if ($recs.Count -eq 1) { Assert-True ($recs[0] -match '\|result=FAIL:DIRTY_WORKTREE$') "dirty worktree: result must be FAIL:DIRTY_WORKTREE -- $($recs[0])" }
        Assert-Equal 0 $r.exit_code "dirty worktree: exit code stays 0"
        Assert-True ($r.notes.Count -eq 1 -and $r.notes[0] -match 'branch=master; .*published=[0-9a-f]{40}; files=.*dirty\.txt') "dirty worktree: Detail names the branch, the published sha and dirty.txt -- $($r.notes -join ' ; ')"
        Assert-True ($null -ne $r.json -and $r.json.reason -eq 'dirty-worktree') "dirty worktree: JSON unchanged -- $($r.out)"
    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }

    # (d) success path: no record-note at all (the backend-failure path throws from Invoke-Backend before any record call)
    $fx = New-ChainFixture
    try {
        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
        $cfg = New-ChainConfig -Fx $fx
        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg
        Assert-Equal 0 $r.exit_code "success path: exit 0 -- $($r.out)"
        Assert-True (@($r.actions | Where-Object { $_ -like 'record-note|*' }).Count -eq 0) "success path: record-note must not be called -- actions: $($r.actions -join ' ; ')"
    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }

    # (f) the backend's own upload fails: no record-note call at all
    $fx = New-ChainFixture
    try {
        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
        $cfg = New-ChainConfig -Fx $fx
        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg -TempWorktree -StubEnv @{ GSUA_STUB_UPLOAD_FAIL = '1' }
        Assert-True ($r.exit_code -ne 0) "backend upload failure: exit code non-zero -- $($r.out)"
        Assert-True (@($r.actions | Where-Object { $_ -like 'sync-upload-ahead|*' }).Count -ge 1) "backend upload failure: the upload was attempted -- actions: $($r.actions -join ' ; ')"
        Assert-True (@($r.actions | Where-Object { $_ -like 'record-note|*' }).Count -eq 0) "backend upload failure: record-note must not be called -- actions: $($r.actions -join ' ; ')"
    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }

    # (e) record-note itself fails: original result and exit code unchanged, a WARN line is printed
    $fx = New-ChainFixture
    try {
        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
        $cfg = New-ChainConfig -Fx $fx
        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg -TempWorktree -StubEnv @{ GSUA_STUB_MERGEFF_FAIL = '1'; GSUA_STUB_RECORD_FAIL = '1' }
        Assert-True ($null -ne $r.json -and $r.json.ok -eq $false -and $r.json.reason -eq 'main-tree-not-fast-forwarded') "record failure: original JSON unchanged -- $($r.out)"
        Assert-Equal 1 $r.exit_code "record failure: original exit code unchanged"
        Assert-True ($r.out -match 'WARNING: git queue sheet record failed') "record failure: a WARN line must be printed -- $($r.out)"
    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
}

# =========================================================================
if ($Only -eq 'end-to-end-disposable-repo-lf-roundtrip' -or $Only -eq 'all') {
    Write-Host "--- end-to-end-disposable-repo-lf-roundtrip (live SSH, disposable NAS repo) ---"
    $RemoteHostName = 'rumi725p.synology.me'
    $Port    = 23231
    $SshUser = 'root'
    $SshKey  = 'C:\Users\Synology\.ssh\id_ed25519'
    $ts      = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $testRoot = "/tmp/gsua-e2e-$ts"

    function Invoke-NasSsh {
        param([string]$Cmd)
        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try { $out = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHostName" $Cmd } finally { $ErrorActionPreference = $prevEAP }
        return $out
    }

    $tmp = New-TempDir
    $clone = Join-Path $tmp 'clone'
    try {
        # synology-git-backend's mutating actions (sync-upload-ahead included)
        # always run `git pull --rebase origin` as part of Invoke-PublishCore
        # unless the caller explicitly passes -SkipRebase (Do-GitSyncUploadAhead
        # does not). Production remote working trees are two-hop mirror clones
        # that always have a real `origin` to rebase against, so a disposable
        # test repo must mirror that shape (bare "origin.git" + a clone of it
        # named "work") rather than a bare `git init` with no origin -- the
        # latter makes the rebase step fail with "'origin' does not appear to
        # be a git repository", which is an incomplete-fixture problem, not a
        # defect in the backend.
        Invoke-NasSsh "mkdir -p '$testRoot' && cd '$testRoot' && git init -q --bare origin.git && git clone -q '$testRoot/origin.git' work && cd work && git config user.email t@t.co && git config user.name t && printf 'seed\n' > seed.txt && git add -A && git commit -q -m seed && git push -q origin master" | Out-Null

        Invoke-GitQuiet @('clone', '-q', '-b', 'master', "ssh://$SshUser@${RemoteHostName}:$Port$testRoot/work", $clone)
        Assert-True (Test-Path (Join-Path $clone '.git')) "local clone of the disposable NAS repo must succeed"

        $preSyncHead = ''
        if (Test-Path (Join-Path $clone '.git')) {
            Push-Location $clone
            try {
                git config user.email test@example.com
                git config user.name test
                git config core.autocrlf true

                # Create local-ahead content with CJK built from code points
                # (never embed raw CJK literals in a .ps1 file on this
                # machine -- ps1-cjk-anchor-mojibake) so the LF-confirmation
                # also exercises non-ASCII content end to end.
                $cjk = [string]([char]0x6e2c) + ([char]0x8a66)
                [IO.File]::WriteAllText((Join-Path $clone 'ahead.txt'), "line one`nline two CJK $cjk`n", [Text.UTF8Encoding]::new($false))
                Invoke-GitQuiet @('checkout', '-f', 'HEAD', '--', 'seed.txt')
                git add -A
                git commit -q -m "local ahead: add ahead.txt"
                $preSyncHead = (& git rev-parse HEAD | Select-Object -Last 1)
            } finally { Pop-Location }

            # Deliberately NOT passing -ConfigPath: this call must use the
            # REAL machine-default config.json (which points at the REAL
            # synology-git-backend.ps1 and real NAS credentials), unlike
            # items 1-4's stub-config isolation.
            $res = Invoke-GitSyncUploadAhead -ClonePath $clone -RemoteRoot "$testRoot/work" -Branch 'master'
            Write-Host $res.out
            Assert-Equal 0 $res.exit_code "live end-to-end git-sync-upload-ahead must succeed -- output: $($res.out)"

            $hexDump = Invoke-NasSsh "cd '$testRoot/work' && git show HEAD:ahead.txt | od -An -tx1"
            $hexFlat = ($hexDump -join ' ')
            Write-Host "  hex dump of committed ahead.txt on NAS: $hexFlat"
            Assert-True ($hexFlat -notmatch '(?i)(^|\s)0d(\s|$)') "committed ahead.txt on NAS must contain NO 0d (CR) byte -- hex dump: $hexFlat"

            Push-Location $clone
            try {
                $branches = @(& git branch --list 'backup/pre-sync-*' | ForEach-Object { $_.Trim(' *') })
                Assert-True ($branches.Count -eq 0) "local clone must have no backup/pre-sync-<ts> branch after the e2e run"
                $remoteHeadSha = (Invoke-NasSsh "cd '$testRoot/work' && git rev-parse HEAD" | Select-Object -Last 1)
                $localHeadSha  = (& git rev-parse HEAD | Select-Object -Last 1)
                Assert-Equal $remoteHeadSha $localHeadSha "local clone HEAD must equal the NAS repo's HEAD after local-align"
            } finally { Pop-Location }
        }
    } finally {
        Invoke-NasSsh "rm -rf '$testRoot'" | Out-Null
        $lsCheck = Invoke-NasSsh "test -e '$testRoot' && echo STILL_EXISTS || echo GONE"
        Assert-True (($lsCheck -join '') -match 'GONE') "disposable NAS test root must be confirmed removed after cleanup -- actual: $lsCheck"
        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# =========================================================================
if ($Only -eq 'e2e-modify-tracked-file' -or $Only -eq 'all') {
    Write-Host "--- e2e-modify-tracked-file (live SSH, disposable NAS repo) ---"
    # Discriminating case for the always-Force fix: modify a file that the
    # NAS repo already tracks. Before the fix the backend baseline guard
    # refused this with "no baseline recorded".
    $RemoteHostName = 'rumi725p.synology.me'
    $Port    = 23231
    $SshUser = 'root'
    $SshKey  = 'C:\Users\Synology\.ssh\id_ed25519'
    $ts      = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $testRoot = "/tmp/gsua-e2e-mod-$ts"

    function Invoke-NasSshMod {
        param([string]$Cmd)
        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try { $out = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHostName" $Cmd } finally { $ErrorActionPreference = $prevEAP }
        return $out
    }

    $tmp = New-TempDir
    $clone = Join-Path $tmp 'clone'
    try {
        Invoke-NasSshMod "mkdir -p '$testRoot' && cd '$testRoot' && git init -q --bare origin.git && git clone -q '$testRoot/origin.git' work && cd work && git config user.email t@t.co && git config user.name t && printf 'seed\n' > seed.txt && git add -A && git commit -q -m seed && git push -q origin master" | Out-Null

        Invoke-GitQuiet @('clone', '-q', '-b', 'master', "ssh://$SshUser@${RemoteHostName}:$Port$testRoot/work", $clone)
        Assert-True (Test-Path (Join-Path $clone '.git')) "local clone of the disposable NAS repo must succeed"

        if (Test-Path (Join-Path $clone '.git')) {
            Push-Location $clone
            try {
                git config user.email test@example.com
                git config user.name test
                git config core.autocrlf false
                [IO.File]::WriteAllText((Join-Path $clone 'seed.txt'), "seed`nmodified-line`n", [Text.UTF8Encoding]::new($false))
                git add -A
                git commit -q -m "local ahead: modify already-tracked seed.txt"
                $expectedBlob = (& git rev-parse 'HEAD:seed.txt' | Select-Object -Last 1)
            } finally { Pop-Location }

            $res = Invoke-GitSyncUploadAhead -ClonePath $clone -RemoteRoot "$testRoot/work" -Branch 'master'
            Write-Host $res.out
            Assert-Equal 0 $res.exit_code "modifying a tracked file must upload successfully -- output: $($res.out)"
            Assert-True ($res.out -notmatch 'no baseline recorded') "output must not contain the baseline-guard refusal -- output: $($res.out)"

            $remoteBlob = (Invoke-NasSshMod "cd '$testRoot/work' && git rev-parse HEAD:seed.txt" | Select-Object -Last 1)
            Assert-Equal $expectedBlob $remoteBlob "NAS seed.txt blob must be byte-identical to the local committed blob"

            Push-Location $clone
            try {
                $remoteHeadSha = (Invoke-NasSshMod "cd '$testRoot/work' && git rev-parse HEAD" | Select-Object -Last 1)
                $localHeadSha  = (& git rev-parse HEAD | Select-Object -Last 1)
                Assert-Equal $remoteHeadSha $localHeadSha "local clone HEAD must equal the NAS repo's HEAD after local-align"
            } finally { Pop-Location }
        }
    } finally {
        Invoke-NasSshMod "rm -rf '$testRoot'" | Out-Null
        $lsCheck = Invoke-NasSshMod "test -e '$testRoot' && echo STILL_EXISTS || echo GONE"
        Assert-True (($lsCheck -join '') -match 'GONE') "disposable NAS test root must be confirmed removed after cleanup -- actual: $lsCheck"
        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# =========================================================================
if ($Only -eq 'e2e-tempworktree-lag-heal' -or $Only -eq 'all') {
    Write-Host "--- e2e-tempworktree-lag-heal (live SSH, disposable NAS repo) ---"
    # The incident this chain exists for: -TempWorktree publishes to upstream only, so the NAS main tree lags it. An untracked file in
    # the main tree forces the temp-worktree path (the main tree is dirty but not on an uploaded path). After the call the main tree,
    # the local clone and the result's head_sha must all be the new upstream tip.
    $RemoteHostName = 'rumi725p.synology.me'
    $Port    = 23231
    $SshUser = 'root'
    $SshKey  = 'C:\Users\Synology\.ssh\id_ed25519'
    $ts      = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $testRoot = "/tmp/gsua-e2e-lag-$ts"

    function Invoke-NasSshLag {
        param([string]$Cmd)
        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try { $out = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHostName" $Cmd } finally { $ErrorActionPreference = $prevEAP }
        return $out
    }

    $tmp = New-TempDir
    $clone = Join-Path $tmp 'clone'
    try {
        Invoke-NasSshLag "mkdir -p '$testRoot' && cd '$testRoot' && git init -q --bare origin.git && git clone -q '$testRoot/origin.git' work && cd work && git config user.email t@t.co && git config user.name t && printf 'seed\n' > seed.txt && git add -A && git commit -q -m seed && git push -q origin master && printf 'peer wip\n' > peer-wip.txt" | Out-Null
        Invoke-GitQuiet @('clone', '-q', '-b', 'master', "ssh://$SshUser@${RemoteHostName}:$Port$testRoot/work", $clone)
        Assert-True (Test-Path (Join-Path $clone '.git')) "local clone of the disposable NAS repo must succeed"
        if (Test-Path (Join-Path $clone '.git')) {
            Push-Location $clone
            try {
                git config user.email test@example.com
                git config user.name test
                git config core.autocrlf false
                [IO.File]::WriteAllText((Join-Path $clone 'seed.txt'), "seed`nlag-heal`n", [Text.UTF8Encoding]::new($false))
                git add -A
                git commit -q -m "local ahead: modify seed.txt"
            } finally { Pop-Location }

            $res = Invoke-GitSyncUploadAhead -ClonePath $clone -RemoteRoot "$testRoot/work" -Branch 'master' -TempWorktree
            Write-Host $res.out
            Assert-Equal 0 $res.exit_code "live -TempWorktree publish with a lagging main tree must finish by itself -- output: $($res.out)"
            $upTip = (Invoke-NasSshLag "cd '$testRoot/origin.git' && git rev-parse master" | Select-Object -Last 1)
            $mainHead = (Invoke-NasSshLag "cd '$testRoot/work' && git rev-parse HEAD" | Select-Object -Last 1)
            $localHead = (& git -C $clone rev-parse HEAD | Select-Object -Last 1)
            $json = $null
            foreach ($l in ($res.out -split "`n")) { if ($l.TrimStart().StartsWith('{')) { try { $json = $l | ConvertFrom-Json } catch { } } }
            Assert-True ($null -ne $json -and $json.ok -eq $true) "result must be ok:true -- output: $($res.out)"
            Assert-Equal $upTip $mainHead "the NAS main tree must have been caught up to the upstream tip"
            Assert-Equal $upTip $localHead "local HEAD must be the upstream tip"
            if ($json) { Assert-Equal $upTip $json.head_sha "head_sha must be the new upstream tip" }
            $peerWip = (Invoke-NasSshLag "cd '$testRoot/work' && cat peer-wip.txt" | Select-Object -Last 1)
            Assert-Equal 'peer wip' $peerWip "the peer's untracked file on the main tree must be left alone"
        }
    } finally {
        Invoke-NasSshLag "rm -rf '$testRoot'" | Out-Null
        $lsCheck = Invoke-NasSshLag "test -e '$testRoot' && echo STILL_EXISTS || echo GONE"
        Assert-True (($lsCheck -join '') -match 'GONE') "disposable NAS test root must be confirmed removed after cleanup -- actual: $lsCheck"
        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# =========================================================================
if ($script:failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $script:failures.Count + " issue(s) (`$Only=$Only):")
    foreach ($f in $script:failures) { Write-Host ("  - " + $f) }
    exit 1
}

Write-Host "[PASS] git-sync-upload-ahead (`$Only=$Only)"
exit 0
