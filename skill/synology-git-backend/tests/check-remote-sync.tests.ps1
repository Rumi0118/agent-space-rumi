# check-remote-sync.tests.ps1
# Mode: Live
# SPEC-8.8  local vs remote content parity after publish (round trip through a throwaway NAS repo)
# Assert local governed files match the remote copy (sha256 parity) after they are published and read back.
# The test creates its own throwaway repo under /tmp/sgb-crsync-<ts> on the NAS (bare + work clone), publishes
# copies of the governed files into it, reads them back and compares with the real local files, then removes
# the throwaway repo. It never touches a real remote repository.
# Uses temporary reads without touching sidecars.
#
# Exit: 0 pass, 1 fail

$ErrorActionPreference = 'Stop'
$sgbAuditLog = Join-Path ([IO.Path]::GetTempPath()) "sgb-live-audit-$PID.log"   # b12: audit logs never go into the asset directory
$root = Join-Path $PSScriptRoot '..'
$backend = Join-Path $root 'synology-git-backend.ps1'
$failures = @()

$ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$testRoot = "/tmp/sgb-crsync-$ts"
$bareRoot = "$testRoot/bare.git"
$workRoot = "$testRoot/work"

$identity = @{
    RemoteHost = 'rumi725p.synology.me'
    Port       = 23231
    SshUser    = 'root'
    SshKey     = (Join-Path $env:USERPROFILE '.ssh\id_ed25519')
    RemoteRoot = $workRoot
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

function Invoke-NasSsh {
    param([string]$Cmd)
    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $out = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $identity.Port -i $identity.SshKey "$($identity.SshUser)@$($identity.RemoteHost)" $Cmd
    } finally { $ErrorActionPreference = $prevEAP }
    return $out
}

$tmpDir = Join-Path $env:TEMP "sgb-remote-check-$([System.Guid]::NewGuid().ToString('N'))"
New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null
$stageDir = Join-Path $tmpDir 'stage'
New-Item -ItemType Directory -Path $stageDir -Force | Out-Null

try {
    # throwaway NAS repo (bare + work clone), seeded with one commit
    Invoke-NasSsh "mkdir -p '$bareRoot' '$workRoot' && cd '$bareRoot' && git init --bare -q && cd '$workRoot' && git clone -q '$bareRoot' . && git config user.email t@t.co && git config user.name t && echo init > seed.txt && git add -A && git commit -q -m seed && git push -q origin master" | Out-Null

    # publish COPIES of the governed files (the upload action removes/restores its local source afterwards)
    $map = @()
    $n = 0
    foreach ($t in $targets) {
        if (-not (Test-Path -LiteralPath $t.local)) { continue }
        $n++
        $copy = Join-Path $stageDir ("f$n-" + [IO.Path]::GetFileName($t.remote))
        Copy-Item -LiteralPath $t.local -Destination $copy
        $map += @{ local = $copy.Replace('\', '/'); remote = $t.remote }
    }
    $fileMapPath = Join-Path $tmpDir 'filemap.json'
    $msgPath = Join-Path $tmpDir 'msg.txt'
    [IO.File]::WriteAllText($fileMapPath, (ConvertTo-Json -InputObject @($map)), [Text.UTF8Encoding]::new($false))
    [IO.File]::WriteAllText($msgPath, "test: governed files round trip`n`nCo-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>", [Text.UTF8Encoding]::new($false))

    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'   # native stderr (git progress) must not abort the run
    & powershell -NoProfile -ExecutionPolicy Bypass -File $backend `
        -Action sync-upload-ahead -RemoteHost $identity.RemoteHost -Port $identity.Port -SshUser $identity.SshUser `
        -SshKey $identity.SshKey -RemoteRoot $identity.RemoteRoot -FileMapFile $fileMapPath -MessageFile $msgPath -Force -AuditLogPath $sgbAuditLog 2>&1 | Out-Null
    $upCode = $LASTEXITCODE
    $ErrorActionPreference = $prevEAP
    if ($upCode -ne 0) { $failures += "publish into the throwaway repo failed (exit $upCode)" }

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
                -RemotePath $t.remote -LocalFile $tmpFile -AuditLogPath $sgbAuditLog 2>&1 | Out-Null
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
} finally {
    Invoke-NasSsh "rm -rf '$testRoot'" | Out-Null
    Remove-Item -Recurse -Force -LiteralPath $tmpDir -ErrorAction SilentlyContinue
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " parity issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] all governed files match remote (throwaway repo $testRoot)"
exit 0
