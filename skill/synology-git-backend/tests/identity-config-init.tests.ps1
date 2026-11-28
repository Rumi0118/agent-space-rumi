# identity-config-init.tests.ps1
# Mode: Offline
# SPEC-8.8  (SPEC-4 row) init-identity-config: create the backend's own identity config.json (local only, never overwrites).
# Covers Contract criteria 1-6: describe/version, creation + read back, no overwrite, argument validation, local-only, error message.
# Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
$script = Join-Path $root 'synology-git-backend.ps1'
$failures = @()
function Expect($name, [bool]$ok, $detail) { if (-not $ok) { $script:failures += "$name : $detail" } }

$tmp = Join-Path ([IO.Path]::GetTempPath()) ('sgb-idci-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null

function Run-Sgb([string[]]$ArgList, [string]$CfgPath) {
    $prevCfg = $env:SGB_CONFIG_PATH
    $env:SGB_CONFIG_PATH = $CfgPath
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $script @ArgList 2>&1 | Out-String
        $code = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prev
        if ($null -eq $prevCfg) { Remove-Item Env:SGB_CONFIG_PATH -ErrorAction SilentlyContinue } else { $env:SGB_CONFIG_PATH = $prevCfg }
    }
    return [pscustomobject]@{ Out = $o; Code = $code }
}

try {
    # criterion 1: describe + version + docs versions
    $d = Run-Sgb @('-Action', 'describe') (Join-Path $tmp 'unused.json')
    $m = $null
    try { $m = $d.Out | ConvertFrom-Json } catch { }
    Expect 'c1-describe-json' ($null -ne $m) "describe output is not JSON: $($d.Out)"
    if ($m) {
        Expect 'c1-capability' (@($m.capabilities) -contains 'init-identity-config') 'describe capabilities lacks init-identity-config'
        Expect 'c1-version' ($m.version -eq '2.37.0') "describe version is not 2.37.0 (got $($m.version))"
    }
    $src = [IO.File]::ReadAllText($script)
    Expect 'c1-validateset' ($src -match "ValidateSet\([^)]*'init-identity-config'") 'ValidateSet lacks init-identity-config'
    $readme = [IO.File]::ReadAllText((Join-Path $root 'README.md'))
    $skill = [IO.File]::ReadAllText((Join-Path $root 'SKILL.md'))
    Expect 'c1-readme-version' ($readme -match 'v2\.37\.0') 'README.md does not carry v2.37.0'
    Expect 'c1-skill-version' ($skill -match 'v2\.37\.0') 'SKILL.md does not carry v2.37.0'

    # criterion 2: create, parent folder created, Resolve-IdentityDefaults reads it back
    $cfg = Join-Path $tmp 'sub\deeper\config.json'
    $r = Run-Sgb @('-Action', 'init-identity-config', '-RemoteHost', 'h.example', '-Port', '2222', '-SshKey', 'C:\k\id', '-SshUser', 'bob') $cfg
    Expect 'c2-exit' ($r.Code -eq 0) "exit $($r.Code): $($r.Out)"
    Expect 'c2-exists' (Test-Path -LiteralPath $cfg -PathType Leaf) 'config.json not created (parent folder not created?)'
    if (Test-Path -LiteralPath $cfg) {
        $j = $null
        try { $j = [IO.File]::ReadAllText($cfg) | ConvertFrom-Json } catch { }
        Expect 'c2-json' ($null -ne $j) 'config.json is not valid JSON'
        if ($j) {
            Expect 'c2-host' ($j.remoteHost -eq 'h.example') "remoteHost=$($j.remoteHost)"
            Expect 'c2-port' (($j.port -is [int] -or $j.port -is [long]) -and [int]$j.port -eq 2222) "port=$($j.port) type=$($j.port.GetType().Name)"
            Expect 'c2-user' ($j.sshUser -eq 'bob') "sshUser=$($j.sshUser)"
            Expect 'c2-key' ($j.sshKey -eq 'C:\k\id') "sshKey=$($j.sshKey)"
        }
        . (Join-Path $root 'identity-defaults.ps1')
        $res = $null
        try { $res = Resolve-IdentityDefaults -Bound @{} -ConfigPath $cfg } catch { $script:failures += "c2-readback : $($_.Exception.Message)" }
        if ($res) {
            Expect 'c2-readback-host' ($res['RemoteHost'] -eq 'h.example') 'readback RemoteHost'
            Expect 'c2-readback-port' ($res['Port'] -eq 2222) 'readback Port'
            Expect 'c2-readback-key' ($res['SshKey'] -eq 'C:\k\id') 'readback SshKey'
            Expect 'c2-readback-user' ($res['SshUser'] -eq 'bob') 'readback SshUser'
        }
    }

    # criterion 4 (default user): SshUser omitted -> root
    $cfgD = Join-Path $tmp 'default-user.json'
    $r = Run-Sgb @('-Action', 'init-identity-config', '-RemoteHost', 'h2.example', '-Port', '22', '-SshKey', 'C:\k\id2') $cfgD
    Expect 'c4-default-exit' ($r.Code -eq 0) "exit $($r.Code): $($r.Out)"
    if (Test-Path -LiteralPath $cfgD) {
        $j2 = [IO.File]::ReadAllText($cfgD) | ConvertFrom-Json
        Expect 'c4-default-user' ($j2.sshUser -eq 'root') "sshUser=$($j2.sshUser)"
    } else { $script:failures += 'c4-default : config not created' }

    # criterion 3: no overwrite
    $before = [IO.File]::ReadAllBytes($cfg)
    $hb = (Get-FileHash -LiteralPath $cfg -Algorithm SHA256).Hash
    $r = Run-Sgb @('-Action', 'init-identity-config', '-RemoteHost', 'other.example', '-Port', '99', '-SshKey', 'C:\k\other') $cfg
    Expect 'c3-exit' ($r.Code -ne 0) 'overwrite attempt exited 0'
    Expect 'c3-hash' ((Get-FileHash -LiteralPath $cfg -Algorithm SHA256).Hash -eq $hb) 'existing config bytes changed'
    Expect 'c3-msg-path' (($r.Out -replace '\s', '') -like ('*' + ($cfg -replace '\s', '') + '*')) "message does not name the path: $($r.Out)"
    Expect 'c3-msg-exists' ($r.Out -match '(?i)exist') "message does not say it exists: $($r.Out)"

    # criterion 4: missing / bad arguments write nothing and name the parameter
    $cases = @(
        @{ n = 'RemoteHost'; a = @('-Port', '22', '-SshKey', 'C:\k\x') },
        @{ n = 'Port'; a = @('-RemoteHost', 'h', '-SshKey', 'C:\k\x') },
        @{ n = 'SshKey'; a = @('-RemoteHost', 'h', '-Port', '22') },
        @{ n = 'Port'; a = @('-RemoteHost', 'h', '-Port', '0', '-SshKey', 'C:\k\x') },
        @{ n = 'Port'; a = @('-RemoteHost', 'h', '-Port', '-5', '-SshKey', 'C:\k\x') }
    )
    $i = 0
    foreach ($c in $cases) {
        $i++
        $cp = Join-Path $tmp ("bad$i\config.json")
        $r = Run-Sgb (@('-Action', 'init-identity-config') + $c.a) $cp
        Expect "c4-bad$i-exit" ($r.Code -ne 0) "exit 0 for missing/bad $($c.n)"
        Expect "c4-bad$i-nothing" (-not (Test-Path -LiteralPath $cp)) 'a file was written'
        Expect "c4-bad$i-msg" ($r.Out -match [regex]::Escape($c.n)) "message does not name $($c.n): $($r.Out)"
    }
    # nothing is filled from an existing config
    $cpFull = Join-Path $tmp 'nofill\config.json'
    $r = Run-Sgb @('-Action', 'init-identity-config', '-RemoteHost', 'h', '-Port', '22') $cfg
    Expect 'c4-nofill-exit' ($r.Code -ne 0) 'missing SshKey filled from existing config'

    # criterion 5: local only: no config, no -RemoteRoot, exit 0
    $cfg5 = Join-Path $tmp 'local\config.json'
    $r = Run-Sgb @('-Action', 'init-identity-config', '-RemoteHost', 'h', '-Port', '22', '-SshKey', 'C:\k\x') $cfg5
    Expect 'c5-exit' ($r.Code -eq 0) "exit $($r.Code): $($r.Out)"
    Expect 'c5-only-target' (@(Get-ChildItem -LiteralPath $tmp -Recurse -File | Where-Object { $_.FullName -like (Join-Path $tmp 'local\*') }).Count -eq 1) 'wrote more than the target file'

    # criterion 6: missing-config message names init-identity-config and the explicit params
    . (Join-Path $root 'identity-defaults.ps1')
    $miss = Join-Path $tmp 'absent.json'
    $msg = ''
    try { Resolve-IdentityDefaults -Bound @{} -ConfigPath $miss | Out-Null } catch { $msg = $_.Exception.Message }
    Expect 'c6-prefix' ($msg -like "Identity config not found: $miss*") "message: $msg"
    foreach ($kw in @('init-identity-config', '-RemoteHost', '-Port', '-SshKey')) {
        Expect "c6-$kw" ($msg.Contains($kw)) "message lacks $kw : $msg"
    }
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

if ($failures.Count -gt 0) {
    Write-Host ("FAIL: " + $failures.Count + " issue(s)")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host 'PASS identity-config-init'
exit 0
