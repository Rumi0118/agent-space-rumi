# publish-staged-deletion.tests.ps1
# Mode: Live
# SPEC-8.7  delete and rename paths
# Live scenarios (disposable /tmp bare+work repo on the NAS, never the real
# agent-space repo) for the staged-deletion / rename-old-path handling in
# Invoke-PublishCore, sync-upload-ahead and remove-commit.
#   S1-*  publish after `git mv` with old+new paths, no -IgnoreNoise
#   S2-*  publish with ONLY the new path (with and without -SkipRebase)
#   S3    sync-upload-ahead with -DeletePaths (S3-gone: already-absent delete path)
#   S4-*  regressions (must be GREEN on old and new code)
#   S5    remove-commit across a rename
# Usage: publish-staged-deletion.tests.ps1 [-Only <scenario-prefix>]
# ASCII only on purpose (CJK would have to be built from code points).

param([string]$Only = 'all')

$ErrorActionPreference = 'Stop'
$sgbAuditLog = Join-Path ([IO.Path]::GetTempPath()) "sgb-live-audit-$PID.log"   # b12: audit logs never go into the asset directory
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'synology-git-backend.ps1'

$RemoteHost = 'rumi725p.synology.me'
$Port       = 23231
$SshUser    = 'root'
$SshKey     = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
$ts         = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$testRoot   = "/tmp/sgb-psd-$ts"
$localDir   = Join-Path $env:TEMP "sgb-psd-$ts"
New-Item -ItemType Directory -Force -Path $localDir | Out-Null
$msgPath    = Join-Path $localDir 'msg.txt'
[IO.File]::WriteAllText($msgPath, "test: staged deletion`n`nCo-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>", [Text.UTF8Encoding]::new($false))

$script:failures = @()
function Assert-True([bool]$Cond, [string]$Note) { if (-not $Cond) { $script:failures += $Note } }

function Invoke-NasSsh([string]$Cmd) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $out = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHost" $Cmd 2>&1 } finally { $ErrorActionPreference = $prev }
    return @($out | ForEach-Object { "$_" })
}

function New-Repo([string]$Name) {
    $bare = "$testRoot/$Name/bare.git"; $work = "$testRoot/$Name/work"
    $cmd = "mkdir -p '$bare' '$work' && cd '$bare' && git init --bare -q && cd '$work' && git clone -q '$bare' . 2>/dev/null; " +
        "git config user.email t@t.co && git config user.name t && git checkout -q -B master && " +
        "mkdir -p dir1/sub 'sp ace' && echo a > a.txt && echo x > dir1/sub/x.txt && echo y > dir1/y.txt && echo z > 'sp ace/z.txt' && mkdir -p dir10 && echo q > dir10/q.txt && " +
        "git add -A && git commit -q -m seed && git push -q -u origin master"
    Invoke-NasSsh $cmd | Out-Null
    return $work
}

function Invoke-Backend([string]$Work, [string[]]$Extra) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $sgbAud = if (@($Extra) -contains '-AuditLogPath') { @() } else { @('-AuditLogPath', $sgbAuditLog) }
    try {
        $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -RemoteHost $RemoteHost -Port $Port -SshUser $SshUser -SshKey $SshKey -RemoteRoot $Work @sgbAud @Extra 2>&1
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $prev }
    return [pscustomobject]@{ Code = $code; Out = (($out | ForEach-Object { "$_" }) -join "`n") }
}

function Get-ErrHint([string]$Out) {
    $m = [regex]::Match($Out, '(?m)^.*(did not match|pathspec|cannot pull|uncommitted changes|fatal:).*$')
    if ($m.Success) { return $m.Value.Trim() } else { return '(no git error line; tail: ' + ((($Out -split "`n") | Select-Object -Last 4) -join ' / ') + ')' }
}

function Get-Porcelain([string]$Work) { return (@(Invoke-NasSsh "cd '$Work' && git status --porcelain --untracked-files=all") | Where-Object { $_ }) -join ';' }
function Get-HeadNames([string]$Work) { return (@(Invoke-NasSsh "cd '$Work' && git show --name-status --format= HEAD") | Where-Object { $_ }) -join ';' }
function Test-Pushed([string]$Work) {
    $h = (Invoke-NasSsh "cd '$Work' && git rev-parse HEAD") -join ''
    $r = (Invoke-NasSsh "cd '$Work' && git fetch -q origin && git rev-parse origin/master") -join ''
    return ($h.Trim() -eq $r.Trim())
}
function Want([string]$Id) { return ($Only -eq 'all' -or $Id -like "$Only*") }

function Test-RenamePublish([string]$Id, [string]$Setup, [string]$PathsArg, [string[]]$Flags, [string]$ExpectInHead) {
    $work = New-Repo $Id
    Invoke-NasSsh "cd '$work' && $Setup" | Out-Null
    $r = Invoke-Backend $work (@('-Action','publish','-MessageFile',$msgPath,'-Paths',$PathsArg) + $Flags)
    Assert-True ($r.Code -eq 0) "$Id publish must succeed without -IgnoreNoise (exit $($r.Code)): $(Get-ErrHint $r.Out)"
    Assert-True ($r.Out -notmatch '-IgnoreNoise set') "$Id must not need -IgnoreNoise"
    $head = Get-HeadNames $work
    foreach ($e in $ExpectInHead.Split('|')) { Assert-True ($head -match [regex]::Escape($e)) "$Id HEAD must contain [$e] but is [$head]" }
    $pp = Get-Porcelain $work
    Assert-True ($pp -eq '') "$Id working tree must be clean after publish, got [$pp]"
    Assert-True (Test-Pushed $work) "$Id HEAD must be pushed upstream"
}

try {
    if (Want 'S1-file')   { Write-Host '--- S1-file';   Test-RenamePublish 'S1-file' 'git mv a.txt b.txt' 'a.txt,b.txt' @() 'a.txt|b.txt' }
    if (Want 'S1-folder') { Write-Host '--- S1-folder'; Test-RenamePublish 'S1-folder' 'git mv dir1 dir9' 'dir1,dir9' @() 'dir1/y.txt|dir9/y.txt|dir9/sub/x.txt' }
    if (Want 'S1-space')  { Write-Host '--- S1-space';  Test-RenamePublish 'S1-space' "git mv 'sp ace/z.txt' 'sp ace/w.txt'" 'sp ace/z.txt,sp ace/w.txt' @() 'sp ace/z.txt|sp ace/w.txt' }

    if (Want 'S1-neg') {
        Write-Host '--- S1-neg (nonexistent path must still fail clearly)'
        $work = New-Repo 'S1-neg'
        Invoke-NasSsh "cd '$work' && echo more >> a.txt" | Out-Null
        $r = Invoke-Backend $work @('-Action','publish','-MessageFile',$msgPath,'-Paths','a.txt,nonexistent.txt','-SkipRebase')
        Assert-True ($r.Code -ne 0) 'S1-neg publish with a nonexistent path must fail'
        Assert-True ($r.Out -match 'did not match any files') "S1-neg failure must carry the pathspec error string: $(Get-ErrHint $r.Out)"
        $stg = (Invoke-NasSsh "cd '$work' && git diff --cached --name-only") -join ''
        Assert-True ($stg.Trim() -eq '') "S1-neg must not leave a half-staged index, got [$stg]"
        $cnt = (Invoke-NasSsh "cd '$work' && git rev-list --count HEAD") -join ''
        Assert-True ($cnt.Trim() -eq '1') "S1-neg must leave history at the seed commit, count=[$cnt]"
    }

    if (Want 'S1-cjk') {
        Write-Host '--- S1-cjk (non-ASCII rename needs no -IgnoreNoise)'
        $zh = [string]::Concat([char]0x4E2D, [char]0x6587)
        $work = New-Repo 'S1-cjk'
        Invoke-NasSsh "cd '$work' && mkdir -p $zh && echo c > $zh/c.txt && git add -A && git commit -q -m cjk && git push -q" | Out-Null
        Invoke-NasSsh "cd '$work' && git mv $zh ${zh}2" | Out-Null
        $r = Invoke-Backend $work @('-Action','publish','-MessageFile',$msgPath,'-Paths',"$zh,${zh}2")
        Assert-True ($r.Code -eq 0) "S1-cjk publish must succeed without -IgnoreNoise (exit $($r.Code)): $(Get-ErrHint $r.Out)"
        Assert-True ((Get-Porcelain $work) -eq '') 'S1-cjk working tree must be clean'
        Assert-True (Test-Pushed $work) 'S1-cjk HEAD must be pushed'
    }

    if (Want 'S1-dir10') {
        Write-Host '--- S1-dir10 (prefix dir1 must not cover sibling dir10)'
        $work = New-Repo 'S1-dir10'
        Invoke-NasSsh "cd '$work' && git mv dir1 dir9 && echo m >> dir10/q.txt" | Out-Null
        $r = Invoke-Backend $work @('-Action','publish','-MessageFile',$msgPath,'-Paths','dir1,dir9')
        Assert-True ($r.Code -ne 0) 'S1-dir10 must refuse the dirty sibling dir10 as noise'
        Assert-True ($r.Out -match 'dir10/q\.txt') 'S1-dir10 refusal must list dir10/q.txt'
    }

    foreach ($skip in @($false, $true)) {
        $id = if ($skip) { 'S2-skiprebase' } else { 'S2-rebase' }
        if (Want $id) {
            Write-Host "--- $id"
            $flags = if ($skip) { @('-SkipRebase') } else { @() }
            Test-RenamePublish $id 'git mv a.txt b.txt' 'b.txt' $flags 'a.txt|b.txt'
        }
    }

    if (Want 'S2-unrelated') {
        Write-Host '--- S2-unrelated (staged noise kept by -IgnoreNoise is not reported and not touched)'
        $work = New-Repo 'S2-unrelated'
        Invoke-NasSsh "cd '$work' && git mv dir1/y.txt dir1/y2.txt && git rm -q -r dir1/sub" | Out-Null
        $r = Invoke-Backend $work @('-Action','publish','-MessageFile',$msgPath,'-Paths','dir1/y2.txt','-IgnoreNoise','-SkipRebase','-AuditLogPath',(Join-Path $localDir 'audit2.log'))
        Assert-True ($r.Code -eq 0) "S2-unrelated publish must succeed (exit $($r.Code)): $(Get-ErrHint $r.Out)"
        Assert-True ($r.Out -notmatch 'WARNING: skipping pull --rebase') 'S2-unrelated must not warn about unrelated staged paths'
        Assert-True ((Get-Porcelain $work) -match 'D  dir1/sub/x\.txt') 'S2-unrelated must leave the unrelated staged deletion alone'
        Assert-True ((Get-HeadNames $work) -match 'y\.txt') 'S2-unrelated HEAD must hold the rename'
    }

    if (Want 'S3') {
        Write-Host '--- S3 (sync-upload-ahead with -DeletePaths)'
        $work = New-Repo 'S3'
        $localUp = Join-Path $localDir 'n.txt'
        [IO.File]::WriteAllText($localUp, "new`n", [Text.UTF8Encoding]::new($false))
        $mapPath = Join-Path $localDir 'map.json'
        [IO.File]::WriteAllText($mapPath, (@(@{ local = $localUp.Replace('\','/'); remote = 'n.txt' }) | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
        $r = Invoke-Backend $work @('-Action','sync-upload-ahead','-FileMapFile',$mapPath,'-MessageFile',$msgPath,'-DeletePaths','a.txt','-Force')
        Assert-True ($r.Code -eq 0) "S3 sync-upload-ahead with delete must succeed (exit $($r.Code)): $(Get-ErrHint $r.Out)"
        $head = Get-HeadNames $work
        Assert-True ($head -match 'A\s+n\.txt' -and $head -match 'D\s+a\.txt') "S3 single commit must hold upload and delete, got [$head]"
        Assert-True ((Get-Porcelain $work) -eq '') 'S3 must not leave a half-finished staged state'
        Assert-True (Test-Pushed $work) 'S3 HEAD must be pushed'
    }

    if (Want 'S3-gone') {
        Write-Host '--- S3-gone (-DeletePaths of an already-absent path is idempotent)'
        $work = New-Repo 'S3-gone'
        $localUp = Join-Path $localDir 'g.txt'
        [IO.File]::WriteAllText($localUp, "g`n", [Text.UTF8Encoding]::new($false))
        $mapPath = Join-Path $localDir 'map-gone.json'
        [IO.File]::WriteAllText($mapPath, (@(@{ local = $localUp.Replace([string][char]92,'/'); remote = 'g.txt' }) | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
        $r = Invoke-Backend $work @('-Action','sync-upload-ahead','-FileMapFile',$mapPath,'-MessageFile',$msgPath,'-DeletePaths','a.txt,never-existed.txt','-Force')
        Assert-True ($r.Code -eq 0) "S3-gone must succeed (exit $($r.Code)): $(Get-ErrHint $r.Out)"
        $head = Get-HeadNames $work
        Assert-True ($head -match 'A\s+g\.txt' -and $head -match 'D\s+a\.txt') "S3-gone commit must hold the upload and the real delete, got [$head]"
        Assert-True ((Get-Porcelain $work) -eq '') 'S3-gone must leave a clean tree'
    }

    if (Want 'S4-plain') {
        Write-Host '--- S4-plain (modified + new file, scoped)'
        $work = New-Repo 'S4-plain'
        Invoke-NasSsh "cd '$work' && echo m >> a.txt && echo n > new.txt" | Out-Null
        $r = Invoke-Backend $work @('-Action','publish','-MessageFile',$msgPath,'-Paths','a.txt,new.txt')
        Assert-True ($r.Code -eq 0) "S4-plain must succeed: $(Get-ErrHint $r.Out)"
        Assert-True ((Get-HeadNames $work) -match 'new\.txt') 'S4-plain HEAD must hold new.txt'
        Assert-True (Test-Pushed $work) 'S4-plain must push'
    }

    if (Want 'S4-noise') {
        Write-Host '--- S4-noise (unrelated dirty file still refused, even beside a rename)'
        $work = New-Repo 'S4-noise'
        Invoke-NasSsh "cd '$work' && git mv a.txt b.txt && echo j > junk.txt" | Out-Null
        $r = Invoke-Backend $work @('-Action','publish','-MessageFile',$msgPath,'-Paths','a.txt,b.txt')
        Assert-True ($r.Code -ne 0) 'S4-noise must be refused'
        Assert-True ($r.Out -match 'outside -Paths scope') 'S4-noise refusal must name the noise-guard message'
        Assert-True ($r.Out -match 'junk\.txt') 'S4-noise refusal must list junk.txt'
        Assert-True ($r.Out -notmatch '(?m)^\s+b\.txt\s*$') 'S4-noise must not list the rename new path as noise'
    }

    if (Want 'S4-ignorenoise') {
        Write-Host '--- S4-ignorenoise (audit log written, noise left untouched)'
        $work = New-Repo 'S4-ignorenoise'
        Invoke-NasSsh "cd '$work' && echo m >> a.txt && echo j > junk.txt" | Out-Null
        $audit = Join-Path $localDir 'audit.log'
        $r = Invoke-Backend $work @('-Action','publish','-MessageFile',$msgPath,'-Paths','a.txt','-IgnoreNoise','-AuditLogPath',$audit)
        Assert-True ($r.Code -eq 0) "S4-ignorenoise must succeed: $(Get-ErrHint $r.Out)"
        Assert-True ((Test-Path $audit) -and ((Get-Content $audit -Raw) -match 'junk\.txt')) 'S4-ignorenoise must append the audit log naming junk.txt'
        Assert-True ((Get-Porcelain $work) -match 'junk\.txt') 'S4-ignorenoise must leave junk.txt untouched'
    }

    if (Want 'S4-addall') {
        Write-Host '--- S4-addall (no -Paths fails closed: BLOCKED, nothing staged, nothing committed)'
        $work = New-Repo 'S4-addall'
        Invoke-NasSsh "cd '$work' && echo m >> a.txt && echo n > new.txt" | Out-Null
        $r = Invoke-Backend $work @('-Action','publish','-MessageFile',$msgPath)
        Assert-True ($r.Code -ne 0) 'S4-addall must be refused without -Paths'
        Assert-True ($r.Out -match '-Paths required') 'S4-addall must say -Paths is required'
        Assert-True ($r.Out -notmatch 'staging ALL pending changes') 'S4-addall must not stage everything'
        Assert-True ((Get-Porcelain $work) -match 'new\.txt') 'S4-addall must leave the working tree as it was'
    }

    if (Want 'S5') {
        Write-Host '--- S5 (remove-commit across a rename)'
        $work = New-Repo 'S5'
        Invoke-NasSsh "cd '$work' && git mv dir1/y.txt dir1/y2.txt" | Out-Null
        $r = Invoke-Backend $work @('-Action','remove-commit','-RemotePath','dir1/y2.txt','-MessageFile',$msgPath)
        Assert-True ($r.Code -eq 0) "S5 remove-commit across rename must succeed (exit $($r.Code)): $(Get-ErrHint $r.Out)"
        $head = Get-HeadNames $work
        Assert-True ($head -match 'y\.txt') "S5 HEAD must record the old path deletion, got [$head]"
        $pp = Get-Porcelain $work
        Assert-True ($pp -eq '') "S5 must leave nothing staged, got [$pp]"
        Assert-True (Test-Pushed $work) 'S5 must push'
    }
}
finally {
    Invoke-NasSsh "rm -rf '$testRoot'" | Out-Null
    Remove-Item -Recurse -Force $localDir -ErrorAction SilentlyContinue
}

if ($script:failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $script:failures.Count + " issue(s) (`$Only=$Only):")
    foreach ($f in $script:failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] publish-staged-deletion (`$Only=$Only)"
exit 0
