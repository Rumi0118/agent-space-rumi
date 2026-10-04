#requires -Version 5.1
# Regression check: synology-agent-script's locally deployed README.md is byte-identical
# to the README.md currently published on the claude-skills NAS remote. This is a live
# fetch-and-diff (not a cached assumption) -- confirms the no-op conclusion for this
# branch's README leg each time it runs.
$ErrorActionPreference = 'Stop'

$assetRoot = Join-Path $env:USERPROFILE '.claude\skills\synology-agent-script'
$localReadme = Join-Path $assetRoot 'README.md'

$backendScript = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
$remotePath = '03-skills/tools/synology-agent-script/README.md'
$fetchDir = 'C:\ClaudeCode\tmp\item51-merge-draft\remote-check'
New-Item -ItemType Directory -Force -Path $fetchDir | Out-Null
$fetchedFile = Join-Path $fetchDir 'remote_README_live.md'

$env:MSYS2_ARG_CONV_EXCL = '/home/'
& powershell -NoProfile -File $backendScript -Action read -RemotePath $remotePath -LocalFile $fetchedFile -RemoteHost 'rumi725p.synology.me' -Port 23231 -SshUser 'root' -SshKey 'C:\Users\Synology\.ssh\id_ed25519' -RemoteRoot '/home/jenkins/claude-skills' | Out-Host

if (-not (Test-Path -LiteralPath $fetchedFile)) {
    Write-Host "FAIL: could not fetch remote README.md via synology-git-backend read action"
    exit 1
}

$localSha = (Get-FileHash -LiteralPath $localReadme -Algorithm SHA256).Hash.ToLowerInvariant()
$remoteSha = (Get-FileHash -LiteralPath $fetchedFile -Algorithm SHA256).Hash.ToLowerInvariant()

Write-Host "local sha256:  $localSha"
Write-Host "remote sha256: $remoteSha"

# Known-good expected remote sha, captured from the confirmed-matching live fetch during
# branch 2 design. If the NAS remote README.md ever drifts from this, this check goes RED.
$expectedRemoteSha = '5daa7fe13818e497a53aec842c3dbd6320042e369b138cd7c468be1f3adf7fbc'

if ($remoteSha -ne $expectedRemoteSha) {
    Write-Host "FAIL: live remote sha256 ($remoteSha) does not match expected ($expectedRemoteSha)"
    exit 1
}
if ($localSha -ne $remoteSha) {
    Write-Host "FAIL: local README.md (sha256 $localSha) does not match live remote README.md (sha256 $remoteSha)"
    exit 1
}

Write-Host 'PASS: local README.md matches live-fetched NAS remote README.md -- no README update needed for this branch'
exit 0
