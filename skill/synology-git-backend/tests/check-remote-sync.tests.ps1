# check-remote-sync.tests.ps1
# Mode: Live
# SPEC-8.8  local vs remote content parity after publish (reads the NAS)
# Assert local governed files match remote after publish (sha256 parity).
# Uses temporary reads without touching sidecars.
#
# Exit: 0 pass, 1 fail

$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
$backend = Join-Path $root 'synology-git-backend.ps1'
$failures = @()

$identity = @{
    RemoteHost = 'rumi725p.synology.me'
    Port       = 23231
    SshUser    = 'root'
    SshKey     = (Join-Path $env:USERPROFILE '.ssh\id_ed25519')
    RemoteRoot = '/home/jenkins/agent-space-rumi'
}
$remoteBase = 'skill/synology-git-backend'

$targets = @(
    @{ local = (Join-Path $root 'README.md');       remote = "$remoteBase/README.md" }
    @{ local = (Join-Path $root 'USER-PROMPT.md');  remote = "$remoteBase/USER-PROMPT.md" }
    @{ local = (Join-Path $root 'SKILL.md');        remote = "$remoteBase/SKILL.md" }
    @{ local = (Join-Path $root 'synology-git-backend.ps1'); remote = "$remoteBase/synology-git-backend.ps1" }
    @{ local = (Join-Path $root 'hooks\hook-pretooluse-version-check.ps1'); remote = "$remoteBase/hooks/hook-pretooluse-version-check.ps1" }
)

# Hash with CRLF normalized to LF (paired CR LF only) so checkout eol differences do not read as drift.
function Get-NormalizedSha256 {
    param([Parameter(Mandatory)][string]$Path)
    $raw = [IO.File]::ReadAllBytes($Path)
    $out = New-Object 'System.Collections.Generic.List[byte]'
    for ($i = 0; $i -lt $raw.Length; $i++) {
        if ($raw[$i] -eq 13 -and ($i + 1) -lt $raw.Length -and $raw[$i + 1] -eq 10) { continue }
        $out.Add($raw[$i])
    }
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try { $h = $sha.ComputeHash($out.ToArray()) } finally { $sha.Dispose() }
    return ([BitConverter]::ToString($h) -replace '-', '').ToLowerInvariant()
}

$tmpDir = Join-Path $env:TEMP "sgb-remote-check-$([System.Guid]::NewGuid().ToString('N'))"
New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null

foreach ($t in $targets) {
    if (-not (Test-Path -LiteralPath $t.local)) {
        $failures += "local missing: $($t.local)"
        continue
    }
    $localHash = Get-NormalizedSha256 -Path $t.local

    $tmpFile = Join-Path $tmpDir ([IO.Path]::GetFileName($t.remote))
    try {
        & $backend -Action read `
            -RemoteHost $identity.RemoteHost -Port $identity.Port -SshUser $identity.SshUser `
            -SshKey $identity.SshKey -RemoteRoot $identity.RemoteRoot `
            -RemotePath $t.remote -LocalFile $tmpFile 2>&1 | Out-Null
    } catch {
        $failures += "read failed for remote $($t.remote): $_"
        continue
    }
    if (-not (Test-Path -LiteralPath $tmpFile)) {
        $failures += "remote read produced no file: $($t.remote)"
        continue
    }
    $remoteHash = Get-NormalizedSha256 -Path $tmpFile
    if ($localHash -ne $remoteHash) {
        $failures += "sha mismatch: $($t.remote)  local=$localHash  remote=$remoteHash"
    }
    Remove-Item -LiteralPath ($tmpFile + '.basehash') -ErrorAction SilentlyContinue
}

Remove-Item -Recurse -Force -LiteralPath $tmpDir -ErrorAction SilentlyContinue

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " parity issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] all governed files match remote"
exit 0
