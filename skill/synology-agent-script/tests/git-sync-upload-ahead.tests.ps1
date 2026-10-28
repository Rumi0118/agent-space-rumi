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
#               filemap-and-delete-dispatch |
#               local-align-after-success | dirty-worktree-aborts |
#               force-forwarded | tempworktree-forwarded | base-commit-forwarded | diverged-refused | fetch-failed-refused |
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
        '    [string]$BranchName',
        ')',
        '$ErrorActionPreference = ''Stop''',
        '# v1.3.9: the wrapper reads the real upstream tip from the NAS leg first. Answered without touching invocations.log / report.json.',
        'if ($Action -eq ''nas-rev-sync'') {',
        '    $tipSha = $env:GSUA_STUB_UPSTREAM_SHA',
        '    Write-Output ((@{ dirty = $false; dirty_files = @(); head_sha = $(if ($env:GSUA_STUB_MAIN_HEAD) { $env:GSUA_STUB_MAIN_HEAD } else { $tipSha }); upstream_sha = $tipSha; ahead = 0; behind = 0; counts_known = $true } | ConvertTo-Json -Compress))',
        '    exit 0',
        '}',
        '$captureDir = $env:GSUA_STUB_CAPTURE_DIR',
        'if (-not $captureDir) { Write-Error "GSUA_STUB_CAPTURE_DIR not set"; exit 9 }',
        'New-Item -ItemType Directory -Path $captureDir -Force | Out-Null',
        'Add-Content -Path (Join-Path $captureDir ''invocations.log'') -Value ([DateTimeOffset]::UtcNow.ToString(''o''))',
        '',
        '$report = [ordered]@{ action = $Action; remote_root = $RemoteRoot; delete_paths = $DeletePaths; force = $Force.IsPresent; base_commit = $BaseCommit; temp_worktree = $TempWorktree.IsPresent; entries = @() }',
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
    $prevMain = $env:GSUA_STUB_MAIN_HEAD
    $env:GSUA_STUB_MAIN_HEAD = $mainTip
    $env:GSUA_STUB_UPSTREAM_SHA = $tipNow
    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { $out = & powershell.exe @cmdArgs 2>&1 } finally { $ErrorActionPreference = $prevEAP; $env:GSUA_STUB_UPSTREAM_SHA = $prevTip; $env:GSUA_STUB_MAIN_HEAD = $prevMain }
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
if ($Only -eq 'diverged-refused' -or $Only -eq 'all') {
    Write-Host "--- diverged-refused ---"
    # Because the backend is always called with -Force, the baseline guard no
    # longer protects against uploading old content over NAS-only changes.
    # The action must refuse when origin/<branch> is not an ancestor of HEAD.
    $fx = New-BareFixture
    $capDir = Join-Path $fx.tmp 'capture'
    try {
        # A second writer advances the NAS branch with a commit the clone lacks.
        Push-Location $fx.seed
        try {
            [IO.File]::WriteAllText((Join-Path $fx.seed 'nas-only.txt'), "nas-only`n", [Text.UTF8Encoding]::new($false))
            git add -A
            git commit -q -m "nas-side commit the clone does not have"
            Invoke-GitQuiet @('push', '-q', 'origin', 'HEAD:master')
        } finally { Pop-Location }

        Push-Location $fx.clone
        try {
            git config core.autocrlf false
            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v2`n", [Text.UTF8Encoding]::new($false))
            git add -A
            git commit -q -m "local ahead: diverged from origin"
        } finally { Pop-Location }

        $env:GSUA_STUB_CAPTURE_DIR = $capDir
        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
        Write-Host $res.out
        Assert-True ($res.exit_code -ne 0) "diverged upload must exit non-zero"
        Assert-True ($res.out -match '(?i)diverge') "output must say the branch has diverged -- actual: $($res.out)"
        Assert-True ($res.out -match '(?i)merge') "output must tell the caller to merge first -- actual: $($res.out)"
        Assert-True (-not (Test-Path (Join-Path $capDir 'invocations.log'))) "backend must NOT be invoked when origin is not an ancestor of HEAD"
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
            Assert-True ($branches.Count -eq 1) "exactly one backup/pre-sync-<ts> branch must be created, found $($branches.Count): $($branches -join ', ')"
            if ($branches.Count -ge 1) {
                $backupSha = (& git rev-parse $branches[0] | Select-Object -Last 1)
                Assert-Equal $preSyncHead $backupSha "backup branch must point at the pre-sync HEAD"
            }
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
                Assert-True ($branches.Count -eq 1) "local clone must have exactly one backup/pre-sync-<ts> branch after the e2e run"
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
if ($script:failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $script:failures.Count + " issue(s) (`$Only=$Only):")
    foreach ($f in $script:failures) { Write-Host ("  - " + $f) }
    exit 1
}

Write-Host "[PASS] git-sync-upload-ahead (`$Only=$Only)"
exit 0
