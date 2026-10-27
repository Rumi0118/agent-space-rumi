# remove-prune-and-write-verify.tests.ps1
# Mode: Live
# SPEC-8.7  delete of the last file in a directory, write verification
# Live scenarios (disposable /tmp repo on the NAS) for synology-git-backend v2.14.0:
#   R1  remove of the only file in a dir prunes the now-empty parent chain, stops at RemoteRoot
#   R2  remove keeps a parent that still has other content
#   R3  remove never deletes RemoteRoot itself even when the whole tree becomes empty
#   W1  write verifies the uploaded file on the remote (size match) and reports OK
# ASCII only. Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
$sgbAuditLog = Join-Path ([IO.Path]::GetTempPath()) "sgb-live-audit-$PID.log"   # b12: audit logs never go into the asset directory
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'synology-git-backend.ps1'
$RemoteHost = 'rumi725p.synology.me'; $Port = 23231; $SshUser = 'root'
$SshKey = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
$ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$testRoot = "/tmp/sgb-rpw-$ts"
$localDir = Join-Path $env:TEMP "sgb-rpw-$ts"
New-Item -ItemType Directory -Force -Path $localDir | Out-Null
$failures = @()
function Assert-True([bool]$c, [string]$n) { if (-not $c) { $script:failures += $n } }
function Invoke-NasSsh([string]$Cmd) {
    $p = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $o = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHost" $Cmd 2>&1 } finally { $ErrorActionPreference = $p }
    return (($o | ForEach-Object { "$_" }) -join "`n").Trim()
}
function Invoke-Backend([string]$Work, [string[]]$Extra) {
    $p = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -RemoteHost $RemoteHost -Port $Port -SshUser $SshUser -SshKey $SshKey -RemoteRoot $Work -AuditLogPath $sgbAuditLog @Extra 2>&1; $c = $LASTEXITCODE } finally { $ErrorActionPreference = $p }
    return [pscustomobject]@{ Code = $c; Out = (($o | ForEach-Object { "$_" }) -join "`n") }
}
try {
    $work = "$testRoot/work"
    Invoke-NasSsh "mkdir -p '$work/a/b/c' '$work/keep/sub' '$work/solo' && cd '$work' && git init -q && echo 1 > a/b/c/f.txt && echo 2 > keep/sub/g.txt && echo 3 > keep/h.txt && echo 4 > solo/only.txt" | Out-Null

    $r = Invoke-Backend $work @('-Action','remove','-RemotePath','a/b/c/f.txt')
    Assert-True ($r.Code -eq 0) "R1 exit $($r.Code): $($r.Out)"
    Assert-True ((Invoke-NasSsh "test -e '$work/a' && echo yes || echo no") -eq 'no') 'R1 empty parent chain a/b/c not pruned'
    Assert-True ((Invoke-NasSsh "test -d '$work' && echo yes || echo no") -eq 'yes') 'R1 RemoteRoot must remain'

    $r = Invoke-Backend $work @('-Action','remove','-RemotePath','keep/sub/g.txt')
    Assert-True ((Invoke-NasSsh "test -e '$work/keep/sub' && echo yes || echo no") -eq 'no') 'R2 empty sub dir not pruned'
    Assert-True ((Invoke-NasSsh "test -f '$work/keep/h.txt' && echo yes || echo no") -eq 'yes') 'R2 non-empty parent keep/ must stay with h.txt'

    $r = Invoke-Backend $work @('-Action','remove','-RemotePath','solo/only.txt')
    $r = Invoke-Backend $work @('-Action','remove','-RemotePath','keep/h.txt')
    Assert-True ((Invoke-NasSsh "test -d '$work/.git' && echo yes || echo no") -eq 'yes') 'R3 .git must remain'
    Assert-True ((Invoke-NasSsh "test -d '$work' && echo yes || echo no") -eq 'yes') 'R3 RemoteRoot itself must never be removed'

    $lf = Join-Path $localDir 'w.txt'
    [IO.File]::WriteAllText($lf, "hello`n", [Text.UTF8Encoding]::new($false))
    # v2.22.0: every upload is checked against the upstream, so the disposable repo needs an origin that has the branch (no upstream copy of n/w.txt).
    Invoke-NasSsh "git init -q --bare '$testRoot/bare.git' && cd '$work' && git remote add origin '$testRoot/bare.git' && git -c user.email=t@t.co -c user.name=t commit -q --allow-empty -m seed && git push -q origin HEAD:refs/heads/`$(git symbolic-ref --short HEAD)" | Out-Null
    $r = Invoke-Backend $work @('-Action','write','-RemotePath','n/w.txt','-LocalFile',$lf,'-Force')
    Assert-True ($r.Code -eq 0 -and $r.Out -match 'OK write') "W1 write failed: $($r.Out)"
    Assert-True ($r.Out -match '(?i)verified') 'W1 output does not mention remote verification'
} finally {
    Invoke-NasSsh "rm -rf '$testRoot'" | Out-Null
    Remove-Item -Recurse -Force $localDir -ErrorAction SilentlyContinue
}
if ($failures.Count -gt 0) { $failures | ForEach-Object { Write-Host "[FAIL] $_" }; exit 1 }
Write-Host '[PASS] remove-prune-and-write-verify'; exit 0
