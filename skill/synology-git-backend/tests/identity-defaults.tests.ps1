# identity-defaults.tests.ps1
# Mode: Offline
# SPEC-8.8  identity default resolution and error messages
# Offline unit tests for Resolve-IdentityDefaults (identity-defaults.ps1).
# Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
$modPath = Join-Path $root 'identity-defaults.ps1'
$failures = @()
if (-not (Test-Path -LiteralPath $modPath)) { Write-Host "FAIL: identity-defaults.ps1 missing: $modPath"; exit 1 }
. $modPath

$tmp = Join-Path ([IO.Path]::GetTempPath()) ('sgb-idd-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null
function New-Cfg($name, $obj) {
    $p = Join-Path $tmp $name
    [IO.File]::WriteAllText($p, ($obj | ConvertTo-Json), (New-Object Text.UTF8Encoding($false)))
    return $p
}
function Expect($name, [bool]$ok, $detail) { if (-not $ok) { $script:failures += "$name : $detail" } }
function Try-Resolve($bound, $path) {
    try { return @{ ok = $true; val = (Resolve-IdentityDefaults -Bound $bound -ConfigPath $path) } }
    catch { return @{ ok = $false; msg = $_.Exception.Message } }
}

try {
    $full = New-Cfg 'full.json' @{ remoteHost = 'h.example'; port = 2222; sshUser = 'bob'; sshKey = 'C:\k\id'; remoteRoot = '/must/be/ignored' }

    # AC-1: nothing bound -> filled from config, remoteRoot never filled
    $r = Try-Resolve @{} $full
    Expect 'fill-all' $r.ok "threw: $($r.msg)"
    if ($r.ok) {
        Expect 'fill-host' ($r.val.RemoteHost -eq 'h.example') "host=$($r.val.RemoteHost)"
        Expect 'fill-port' ([int]$r.val.Port -eq 2222) "port=$($r.val.Port)"
        Expect 'fill-user' ($r.val.SshUser -eq 'bob') "user=$($r.val.SshUser)"
        Expect 'fill-key'  ($r.val.SshKey -eq 'C:\k\id') "key=$($r.val.SshKey)"
        Expect 'no-remoteRoot' (-not $r.val.ContainsKey('RemoteRoot')) 'RemoteRoot must never come from config'
    }

    # AC-2: explicit params win
    $r = Try-Resolve @{ RemoteHost = 'x'; Port = 1 } $full
    Expect 'explicit-ok' $r.ok "threw: $($r.msg)"
    if ($r.ok) {
        Expect 'explicit-host-not-overridden' (-not $r.val.ContainsKey('RemoteHost')) 'bound RemoteHost must not be returned'
        Expect 'explicit-port-not-overridden' (-not $r.val.ContainsKey('Port')) 'bound Port must not be returned'
        Expect 'explicit-key-filled' ($r.val.SshKey -eq 'C:\k\id') 'unbound SshKey still filled'
    }

    # all four bound -> config not needed (missing file is fine)
    $r = Try-Resolve @{ RemoteHost = 'x'; Port = 1; SshUser = 'u'; SshKey = 'k' } (Join-Path $tmp 'nope.json')
    Expect 'all-bound-no-config-needed' ($r.ok -and $r.val.Count -eq 0) "ok=$($r.ok) msg=$($r.msg)"

    # AC-3: missing / incomplete / invalid config -> clear error
    $miss = Join-Path $tmp 'absent.json'
    $r = Try-Resolve @{} $miss
    Expect 'missing-file-throws' (-not $r.ok) 'expected throw'
    if (-not $r.ok) { Expect 'missing-file-names-path' ($r.msg -like "*$miss*") "msg=$($r.msg)" }

    $inc = New-Cfg 'inc.json' @{ remoteHost = 'h'; sshKey = 'k' }
    $r = Try-Resolve @{} $inc
    Expect 'incomplete-throws' (-not $r.ok) 'expected throw'
    if (-not $r.ok) {
        Expect 'incomplete-names-field' ($r.msg -match 'port') "msg=$($r.msg)"
        Expect 'incomplete-names-path' ($r.msg -like "*$inc*") "msg=$($r.msg)"
    }

    $bad = Join-Path $tmp 'bad.json'; [IO.File]::WriteAllText($bad, '{ not json')
    $r = Try-Resolve @{} $bad
    Expect 'invalid-json-throws' (-not $r.ok) 'expected throw'

    # sshUser optional in config
    $nouser = New-Cfg 'nouser.json' @{ remoteHost = 'h'; port = 22; sshKey = 'k' }
    $r = Try-Resolve @{} $nouser
    Expect 'nouser-ok' ($r.ok -and -not $r.val.ContainsKey('SshUser')) "ok=$($r.ok) msg=$($r.msg)"


    # rework (QA M1): host/port/key explicit, SshUser omitted -> config NOT needed (pre-v2.16.0 behaviour)
    $r = Try-Resolve @{ RemoteHost = 'x'; Port = 1; SshKey = 'k' } (Join-Path $tmp 'nope2.json')
    Expect 'sshuser-unbound-no-config-needed' ($r.ok -and $r.val.Count -eq 0) "ok=$($r.ok) msg=$($r.msg)"
    # SshUser unbound + config present but others bound -> SshUser still not forced to read config
    $r = Try-Resolve @{ SshUser = 'u' } $inc
    Expect 'inc-but-fields-needed-throws' (-not $r.ok) 'host/port/key unbound with incomplete config must throw'
    # rework (QA m2): non-numeric port names field and path
    $badport = New-Cfg 'badport.json' @{ remoteHost = 'h'; port = 'abc'; sshKey = 'k' }
    $r = Try-Resolve @{} $badport
    Expect 'nonnumeric-port-throws' (-not $r.ok) 'expected throw'
    if (-not $r.ok) { Expect 'nonnumeric-port-names-field-and-path' ($r.msg -match 'port' -and $r.msg -like "*$badport*") "msg=$($r.msg)" }

    # config path: env override and default under APPDATA
    $old = $env:SGB_CONFIG_PATH
    try {
        $env:SGB_CONFIG_PATH = $full
        Expect 'env-override' ((Get-IdentityConfigPath) -eq $full) 'SGB_CONFIG_PATH not honoured'
        $env:SGB_CONFIG_PATH = $null
        $d = Get-IdentityConfigPath
        Expect 'default-path' ($d -like '*synology-git-backend*config.json' -and $d -notlike '*synology-agent-script*') "default=$d"
    } finally { $env:SGB_CONFIG_PATH = $old }
} finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }

if ($failures.Count) { $failures | ForEach-Object { Write-Host "FAIL: $_" }; exit 1 }
Write-Host 'PASS: identity-defaults'
exit 0
