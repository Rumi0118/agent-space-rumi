# identity-defaults.ps1
# Pure helpers (dot-sourced by synology-git-backend.ps1): resolve the connection identity
# (RemoteHost / Port / SshUser / SshKey) from the backend's OWN config file when the caller did not
# pass them explicitly. Reads only %APPDATA%\synology-git-backend\config.json (override: env
# SGB_CONFIG_PATH); never reads any other asset's config, and never supplies RemoteRoot.
# ASCII-only messages (Windows PowerShell 5.1 console safe).

function Get-IdentityConfigPath {
    if ($env:SGB_CONFIG_PATH) { return $env:SGB_CONFIG_PATH }
    $base = $env:APPDATA
    if (-not $base) { $base = Join-Path $HOME 'AppData\Roaming' }
    return (Join-Path (Join-Path $base 'synology-git-backend') 'config.json')
}

function Resolve-IdentityDefaults {
    param(
        [Parameter(Mandatory = $true)][hashtable]$Bound,
        [Parameter(Mandatory = $true)][string]$ConfigPath
    )
    $names = @('RemoteHost', 'Port', 'SshUser', 'SshKey')
    $unbound = @($names | Where-Object { -not $Bound.ContainsKey($_) })
    $result = @{}
    # SshUser alone never forces a config read (it has a built-in default of 'root'); the config is
    # only needed when at least one of RemoteHost / Port / SshKey is omitted.
    $needCfg = @($unbound | Where-Object { $_ -ne 'SshUser' })
    if ($needCfg.Count -eq 0) { return $result }

    if (-not (Test-Path -LiteralPath $ConfigPath -PathType Leaf)) {
        throw "Identity config not found: $ConfigPath. Create it with: synology-git-backend.ps1 -Action init-identity-config -RemoteHost <host> -Port <port> -SshKey <key path> [-SshUser <user>], or pass -RemoteHost -Port -SshKey explicitly."
    }
    try {
        $cfg = (Get-Content -LiteralPath $ConfigPath -Raw -Encoding UTF8) | ConvertFrom-Json
    } catch {
        throw "Identity config is not valid JSON: $ConfigPath ($($_.Exception.Message))"
    }
    if ($null -eq $cfg) { throw "Identity config is empty: $ConfigPath" }

    $map = @{ RemoteHost = 'remoteHost'; Port = 'port'; SshKey = 'sshKey' }
    $missing = @()
    foreach ($k in $map.Keys) {
        $v = $cfg.($map[$k])
        if ($null -eq $v -or "$v" -eq '') { $missing += $map[$k] }
    }
    if ($missing.Count -gt 0) {
        throw "Identity config $ConfigPath is missing required field(s): $(($missing | Sort-Object) -join ', ')"
    }
    foreach ($k in $unbound) {
        if ($k -eq 'SshUser') {
            if ($cfg.sshUser) { $result['SshUser'] = [string]$cfg.sshUser }
        } elseif ($k -eq 'Port') {
            $pn = 0
            if (-not [int]::TryParse("$($cfg.port)", [ref]$pn)) { throw "Identity config $ConfigPath has a non-numeric 'port': $($cfg.port)" }
            $result['Port'] = $pn
        } else {
            $result[$k] = [string]$cfg.($map[$k])
        }
    }
    return $result
}
