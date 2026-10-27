# publish-dir-prefix-nested.tests.ps1
# Mode: Live
# SPEC-8.1  scoped publish with a directory prefix, files outside the scope untouched
# Live (disposable /tmp repo on the NAS): publish -Paths with a DIRECTORY prefix must recursively
# cover new files in nested subdirectories (old pitfall: noise-guard refused them).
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
    $bare = "$testRoot/bare.git"; $work = "$testRoot/work"
    $mk = "mkdir -p '$bare' '$work' && cd '$bare' && git init --bare -q && cd '$work' && git clone -q '$bare' . 2>/dev/null; git config user.email t@t.co && git config user.name t && git checkout -q -B master && mkdir -p evidence && echo seed > evidence/old.txt && git add -A && git commit -q -m seed && git push -q -u origin master && mkdir -p evidence/diffs && echo a > evidence/new1.txt && echo b > evidence/diffs/a.diff && echo c > evidence/diffs/b.diff"
    Invoke-NasSsh $mk | Out-Null
    $p = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -RemoteHost $RemoteHost -Port $Port -SshUser $SshUser -SshKey $SshKey -RemoteRoot $work -Action publish -MessageFile $msg -Paths 'evidence/' -AuditLogPath $sgbAuditLog 2>&1 } finally { $ErrorActionPreference = $p }
    $out = ($o | ForEach-Object { "$_" }) -join "`n"
    if ($out -match 'refused') { $failures += 'publish refused nested files as noise' }
    $cnt = Invoke-NasSsh "cd '$work' && git ls-tree -r HEAD --name-only | grep -c 'evidence/'"
    if ($cnt -ne '4') { $failures += "expected 4 files under evidence/, got '$cnt'" }
} finally {
    Invoke-NasSsh "rm -rf '$testRoot'" | Out-Null
    Remove-Item -Recurse -Force $localDir -ErrorAction SilentlyContinue
}
if ($failures.Count -gt 0) { $failures | ForEach-Object { Write-Host "[FAIL] $_" }; exit 1 }
Write-Host '[PASS] publish-dir-prefix-nested'; exit 0
