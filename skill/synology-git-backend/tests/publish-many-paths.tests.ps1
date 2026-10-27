# publish-many-paths.tests.ps1
# Mode: Live
# SPEC-8.1  scoped publish with a large path list
# Live (disposable /tmp repo on the NAS): publish -Paths with a large path list must not exceed the
# Windows command-line limit (classify step used to build ONE ssh command for all paths).
# ASCII only. Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
$sgbAuditLog = Join-Path ([IO.Path]::GetTempPath()) "sgb-live-audit-$PID.log"   # b12: audit logs never go into the asset directory
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'synology-git-backend.ps1'
$RemoteHost = 'rumi725p.synology.me'; $Port = 23231; $SshUser = 'root'
$SshKey = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
$ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$testRoot = "/tmp/sgb-mp-$ts"; $localDir = Join-Path $env:TEMP "sgb-mp-$ts"
New-Item -ItemType Directory -Force -Path $localDir | Out-Null
$msg = Join-Path $localDir 'msg.txt'
[IO.File]::WriteAllText($msg, "test: many paths`n`nCo-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>", [Text.UTF8Encoding]::new($false))
function Invoke-NasSsh([string]$Cmd) {
    $p = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $o = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHost" $Cmd 2>&1 } finally { $ErrorActionPreference = $p }
    return (($o | ForEach-Object { "$_" }) -join "`n").Trim()
}
$failures = @()
try {
    $bare = "$testRoot/bare.git"; $work = "$testRoot/work"; $n = 120
    $mk = "mkdir -p '$bare' '$work' && cd '$bare' && git init --bare -q && cd '$work' && git clone -q '$bare' . 2>/dev/null; git config user.email t@t.co && git config user.name t && git checkout -q -B master && echo seed > seed.txt && git add -A && git commit -q -m seed && git push -q -u origin master && mkdir -p some/deeply/nested/directory/for/length && for i in `$(seq 1 $n); do echo x > some/deeply/nested/directory/for/length/file-with-a-long-name-number-`$i.txt; done"
    Invoke-NasSsh $mk | Out-Null
    $paths = (1..$n | ForEach-Object { "some/deeply/nested/directory/for/length/file-with-a-long-name-number-$_.txt" }) -join ','
    $p = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -RemoteHost $RemoteHost -Port $Port -SshUser $SshUser -SshKey $SshKey -RemoteRoot $work -Action publish -MessageFile $msg -Paths $paths -AuditLogPath $sgbAuditLog 2>&1; $code = $LASTEXITCODE } finally { $ErrorActionPreference = $p }
    $out = ($o | ForEach-Object { "$_" }) -join "`n"
    if ($out -match "too long") { $failures += 'command line too long' }
    $cnt = Invoke-NasSsh "cd '$work' && git ls-tree -r HEAD --name-only | grep -c file-with-a-long-name"
    if ($cnt -ne "$n") { $failures += "expected $n committed files, got '$cnt'" }
} finally {
    Invoke-NasSsh "rm -rf '$testRoot'" | Out-Null
    Remove-Item -Recurse -Force $localDir -ErrorAction SilentlyContinue
}
if ($failures.Count -gt 0) { $failures | ForEach-Object { Write-Host "[FAIL] $_" }; exit 1 }
Write-Host '[PASS] publish-many-paths'; exit 0
