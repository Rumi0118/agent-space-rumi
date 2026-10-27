# identity-defaults-live.tests.ps1
# Mode: Live
# SPEC-8.8  identity defaults resolve to the same connection (read-only against the NAS)
# Live (read-only) integration tests: backend actions work with ONLY -Action + -RemoteRoot when
# %APPDATA%\synology-git-backend\config.json exists. SKIP (exit 0) when the config or the NAS is absent.
# Read-only actions only (list/status/read); nothing is written to the remote.
# Exit: 0 pass or skip, 1 fail
$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
$ps1 = Join-Path $root 'synology-git-backend.ps1'
. (Join-Path $root 'identity-defaults.ps1')
$remoteRoot = '/home/jenkins/agent-space-rumi'
$failures = @()

$cfgPath = Get-IdentityConfigPath
if (-not (Test-Path -LiteralPath $cfgPath)) { Write-Host "SKIP: no identity config at $cfgPath"; exit 0 }

function Invoke-Backend([string[]]$ArgList) {
    $eap = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $ps1 @ArgList 2>&1 | ForEach-Object { "$_" }
    $code = $LASTEXITCODE; $ErrorActionPreference = $eap
    return @{ code = $code; text = ($out -join "`n") }
}
function Expect($name, [bool]$ok, $detail) { if (-not $ok) { $script:failures += "$name : $detail" } }

# reachability probe (also AC-1: only -Action and -RemoteRoot)
$p = Invoke-Backend @('-Action','list','-RemoteRoot',$remoteRoot)
if ($p.code -ne 0 -and $p.text -match 'ssh|Could not resolve|timed out|refused|NOT_FOUND') { Write-Host "SKIP: NAS unreachable or root absent: $($p.text.Substring(0,[Math]::Min(120,$p.text.Length)))"; exit 0 }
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
$old = $env:SGB_CONFIG_PATH
try {
    $env:SGB_CONFIG_PATH = $missingCfg
    $c = Invoke-Backend @('-Action','list','-RemoteRoot',$remoteRoot)
    Expect 'missing-config-names-path' ($c.code -ne 0 -and $c.text.Contains($missingCfg)) "exit=$($c.code) $($c.text)"
} finally { $env:SGB_CONFIG_PATH = $old }

if ($failures.Count) { $failures | ForEach-Object { Write-Host "FAIL: $_" }; exit 1 }
Write-Host 'PASS: identity-defaults-live'
exit 0
