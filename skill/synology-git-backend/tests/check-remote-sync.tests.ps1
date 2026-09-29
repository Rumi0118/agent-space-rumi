# check-remote-sync.tests.ps1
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
    SshKey     = 'C:\Users\Synology\.ssh\id_ed25519'
    RemoteRoot = '/home/jenkins/claude-skills'
}
$remoteBase = '03-skills/tools/synology-git-backend'

$targets = @(
    @{ local = (Join-Path $root 'README.md');       remote = "$remoteBase/README.md" }
    @{ local = (Join-Path $root 'USER-PROMPT.md');  remote = "$remoteBase/USER-PROMPT.md" }
    @{ local = (Join-Path $root 'SKILL.md');        remote = "$remoteBase/SKILL.md" }
    @{ local = (Join-Path $root 'synology-git-backend.ps1'); remote = "$remoteBase/synology-git-backend.ps1" }
    @{ local = (Join-Path $root 'hooks\hook-pretooluse-version-check.ps1'); remote = "$remoteBase/hooks/hook-pretooluse-version-check.ps1" }
)

$tmpDir = Join-Path $env:TEMP "sgb-remote-check-$([System.Guid]::NewGuid().ToString('N'))"
New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null

foreach ($t in $targets) {
    if (-not (Test-Path -LiteralPath $t.local)) {
        $failures += "local missing: $($t.local)"
        continue
    }
    $localHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $t.local).Hash.ToLowerInvariant()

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
    $remoteHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $tmpFile).Hash.ToLowerInvariant()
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
