# identity-defaults-live.tests.ps1
# Mode: Live
# SPEC-8.8  identity defaults resolve to the same connection (throwaway NAS repo under /tmp/sgb-*)
# Live integration tests: backend actions work with ONLY -Action + -RemoteRoot when the backend's identity config
# exists. The test writes its own config (env SGB_CONFIG_PATH -> a temp file) and creates its own throwaway repo
# /tmp/sgb-idlive-<ts> on the NAS (bare + work clone); it never touches a real remote repository. The throwaway
# repo is removed at the end. SKIP (exit 0) when the NAS is unreachable.
# Read-only actions only (list/status) against the throwaway repo.
# Exit: 0 pass or skip, 1 fail
$ErrorActionPreference = 'Stop'
$sgbAuditLog = Join-Path ([IO.Path]::GetTempPath()) "sgb-live-audit-$PID.log"   # b12: audit logs never go into the asset directory
$root = Join-Path $PSScriptRoot '..'
$ps1 = Join-Path $root 'synology-git-backend.ps1'
. (Join-Path $root 'identity-defaults.ps1')
$failures = @()

$RemoteHost = 'rumi725p.synology.me'
$Port       = 23231
$SshUser    = 'root'
$SshKey     = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
$ts         = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$testRoot   = "/tmp/sgb-idlive-$ts"
$bareRoot   = "$testRoot/bare.git"
$remoteRoot = "$testRoot/work"

function Invoke-NasSsh {
    param([string]$Cmd)
    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $out = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHost" $Cmd
    } finally { $ErrorActionPreference = $prevEAP }
    return $out
}

function Invoke-Backend([string[]]$ArgList) {
    $eap = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $ps1 @ArgList -AuditLogPath $sgbAuditLog 2>&1 | ForEach-Object { "$_" }
    $code = $LASTEXITCODE; $ErrorActionPreference = $eap
    return @{ code = $code; text = ($out -join "`n") }
}
function Expect($name, [bool]$ok, $detail) { if (-not $ok) { $script:failures += "$name : $detail" } }

$cfgPath = Join-Path ([IO.Path]::GetTempPath()) ('sgb-idlive-config-' + [guid]::NewGuid().ToString('N') + '.json')
$old = $env:SGB_CONFIG_PATH
try {
    $cfg = @{ remoteHost = $RemoteHost; port = $Port; sshUser = $SshUser; sshKey = $SshKey }
    [IO.File]::WriteAllText($cfgPath, ($cfg | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
    $env:SGB_CONFIG_PATH = $cfgPath
    if ((Get-IdentityConfigPath) -ne $cfgPath) { throw "Get-IdentityConfigPath did not honour SGB_CONFIG_PATH" }

    Invoke-NasSsh "mkdir -p '$bareRoot' '$remoteRoot' && cd '$bareRoot' && git init --bare -q && cd '$remoteRoot' && git clone -q '$bareRoot' . && git config user.email t@t.co && git config user.name t && echo init > seed.txt && git add -A && git commit -q -m seed && git push -q origin master" | Out-Null

    # reachability probe (also AC-1: only -Action and -RemoteRoot)
    $p = Invoke-Backend @('-Action','list','-RemoteRoot',$remoteRoot)
    if ($p.code -ne 0 -and $p.text -match 'ssh|Could not resolve|timed out|refused|NOT_FOUND') { Write-Host "SKIP: NAS unreachable or throwaway root absent: $($p.text.Substring(0,[Math]::Min(120,$p.text.Length)))"; exit 0 }
    Expect 'list-only-action-and-root' ($p.code -eq 0) "exit=$($p.code) $($p.text)"

    $s = Invoke-Backend @('-Action','status','-RemoteRoot',$remoteRoot)
    Expect 'status-only-action-and-root' ($s.code -eq 0) "exit=$($s.code) $($s.text)"

    # AC-2: explicit param wins over config (bogus host must fail even though config has a good one)
    $e = Invoke-Backend @('-Action','list','-RemoteRoot',$remoteRoot,'-RemoteHost','invalid.invalid')
    Expect 'explicit-host-wins' ($e.code -ne 0) 'bogus explicit -RemoteHost still succeeded (config overrode explicit)'

    # AC-4: missing -RemoteRoot still errors, never filled from config
    $m = Invoke-Backend @('-Action','list')
    Expect 'missing-remoteroot-errors' ($m.code -ne 0 -and $m.text -match 'Missing required identity params' -and $m.text -match 'RemoteRoot') "exit=$($m.code) $($m.text)"

    # AC-3: absent config -> clear error naming the path
    $missingCfg = Join-Path ([IO.Path]::GetTempPath()) ('sgb-absent-' + [guid]::NewGuid().ToString('N') + '.json')
    $env:SGB_CONFIG_PATH = $missingCfg
    $c = Invoke-Backend @('-Action','list','-RemoteRoot',$remoteRoot)
    Expect 'missing-config-names-path' ($c.code -ne 0 -and $c.text.Contains($missingCfg)) "exit=$($c.code) $($c.text)"
} finally {
    $env:SGB_CONFIG_PATH = $old
    Invoke-NasSsh "rm -rf '$testRoot'" | Out-Null
    Remove-Item -LiteralPath $cfgPath -Force -ErrorAction SilentlyContinue
}

if ($failures.Count) { $failures | ForEach-Object { Write-Host "FAIL: $_" }; exit 1 }
Write-Host "PASS: identity-defaults-live (throwaway repo $testRoot)"
exit 0
