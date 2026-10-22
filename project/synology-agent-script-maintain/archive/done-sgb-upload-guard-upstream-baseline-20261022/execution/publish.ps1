# publish.ps1 -- publish the worktree HEAD (relative to fetched origin/master) to the agent-space-rumi NAS through the
# v2.22.0 backend of the worktree: sync-upload-ahead -TempWorktree with -BaseCommit = origin/master tip (upload guard).
param([string]$Since = '', [string]$Base = '', [string]$Wt = 'C:/Users/rumilu/AppData/Local/Temp/wt-sgbguard', [string]$RemoteRoot = '/home/jenkins/agent-space-rumi', [string]$Msg = 'sgb v2.22.0 upload guard: -BaseCommit upstream baseline guard on every upload path (todo-sgb-upload-guard-upstream-baseline-20261022)')
$ErrorActionPreference = 'Stop'
$enc = [Text.UTF8Encoding]::new($false)
Set-Location $Wt
if (-not $Base) { & git fetch -q origin master }
$base = if ($Base) { $Base } else { ("$(& git rev-parse --verify 'origin/master^{commit}')").Trim() }
if (-not $Base) { & git merge-base --is-ancestor $base HEAD }
if (-not $Base -and $LASTEXITCODE -ne 0) { throw "origin/master $base is not an ancestor of HEAD; merge it first" }
$lines = @(& git -c core.quotepath=false diff --name-status --no-renames $(if ($Since) { $Since } else { $base }) HEAD)
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('sgbpub-' + [guid]::NewGuid().ToString('N')); New-Item -ItemType Directory $tmp | Out-Null
$map = @(); $del = @()
foreach ($l in $lines) {
    $st, $p = $l -split "`t", 2
    if ($st -eq 'D') { $del += $p; continue }
    $blob = Join-Path $tmp ([guid]::NewGuid().ToString('N') + '.blob')
    & cmd.exe /c "git show `"HEAD:$p`" > `"$blob`" 2>NUL"
    if ($LASTEXITCODE -ne 0) { throw "git show HEAD:$p failed" }
    $c = $enc.GetString([IO.File]::ReadAllBytes($blob)); Remove-Item $blob
    $c = ($c -replace "`r`n", "`n") -replace "`r", "`n"
    if ($c.Length -gt 0 -and -not $c.EndsWith("`n")) { $c += "`n" }
    $lp = Join-Path $tmp ([guid]::NewGuid().ToString('N') + '-' + [IO.Path]::GetFileName($p))
    [IO.File]::WriteAllText($lp, $c, $enc)
    $map += [ordered]@{ local = $lp.Replace('\', '/'); remote = $p }
}
$mf = Join-Path $tmp 'filemap.json'; [IO.File]::WriteAllText($mf, (@($map) | ConvertTo-Json -Depth 6), $enc)
$mg = Join-Path $tmp 'message.txt'
[IO.File]::WriteAllText($mg, "$Msg`n`nbase=$base uploads=$($map.Count) deletes=$($del.Count)`n`nCo-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>", $enc)
$a = @{
    Action = 'sync-upload-ahead'; RemoteHost = 'rumi725p.synology.me'; Port = 23231; SshUser = 'root'; SshKey = 'C:/Users/rumilu/.ssh/id_ed25519'
    RemoteRoot = $RemoteRoot; FileMapFile = $mf; MessageFile = $mg; Force = $true; BaseCommit = $base; TempWorktree = $true
}
if ($del.Count) { $a['DeletePaths'] = ($del -join ',') }
Write-Host "base=$base uploads=$($map.Count) deletes=$($del -join ',')"
& "$Wt/skill/synology-git-backend/synology-git-backend.ps1" @a
$code = $LASTEXITCODE
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
exit $code
