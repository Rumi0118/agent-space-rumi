#requires -Version 5.1
# Regression check: locally deployed SKILL.md / script\synology-agent-script.ps1 for
# synology-agent-script are byte-identical (after LF normalization) to the approved
# merge drafts, each file's .basehash sidecar is fresh, and SKILL.md still documents
# all 6 synology-agent-script README goal bullets plus the new archive-move /
# guarded-replace / git-sync-* content.
$ErrorActionPreference = 'Stop'

$assetRoot = Join-Path $env:USERPROFILE '.claude\skills\synology-agent-script'
$draftRoot = 'C:\ClaudeCode\tmp\item51-merge-draft'

$pairs = @(
    @{ Local = Join-Path $assetRoot 'SKILL.md'; Draft = Join-Path $draftRoot 'draft_synology-agent-script_SKILL.md' },
    @{ Local = Join-Path $assetRoot 'script\synology-agent-script.ps1'; Draft = Join-Path $draftRoot 'draft_synology-agent-script.ps1' }
)

function Get-NormalizedBytes {
    param([string]$Path)
    $bytes = [System.IO.File]::ReadAllBytes($Path)
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
        $bytes = $bytes[3..($bytes.Length - 1)]
    }
    $text = [System.Text.Encoding]::UTF8.GetString($bytes)
    $text = $text -replace "`r`n", "`n"
    return [System.Text.Encoding]::UTF8.GetBytes($text)
}

$fail = $false

foreach ($pair in $pairs) {
    if (-not (Test-Path -LiteralPath $pair.Local)) {
        Write-Host "FAIL: local file missing: $($pair.Local)"
        $fail = $true
        continue
    }
    $localBytes = Get-NormalizedBytes -Path $pair.Local
    $draftBytes = Get-NormalizedBytes -Path $pair.Draft
    if ([System.BitConverter]::ToString($localBytes) -ne [System.BitConverter]::ToString($draftBytes)) {
        Write-Host "FAIL: content mismatch between $($pair.Local) and draft $($pair.Draft)"
        $fail = $true
    } else {
        Write-Host "OK: $($pair.Local) matches draft (LF/BOM-normalized)"
    }

    $basehashPath = "$($pair.Local).basehash"
    if (-not (Test-Path -LiteralPath $basehashPath)) {
        Write-Host "FAIL: missing .basehash sidecar for $($pair.Local)"
        $fail = $true
        continue
    }
    $expectedHash = (Get-FileHash -LiteralPath $pair.Local -Algorithm SHA256).Hash.ToLowerInvariant()
    $sidecarContent = (Get-Content -LiteralPath $basehashPath -Raw).Trim().ToLowerInvariant()
    if ($sidecarContent -notmatch [regex]::Escape($expectedHash)) {
        Write-Host "FAIL: .basehash sidecar stale for $($pair.Local) (expected $expectedHash, got $sidecarContent)"
        $fail = $true
    } else {
        Write-Host "OK: .basehash sidecar fresh for $($pair.Local)"
    }
}

$skillPath = Join-Path $assetRoot 'SKILL.md'
if (Test-Path -LiteralPath $skillPath) {
    $skillContent = Get-Content -LiteralPath $skillPath -Raw -Encoding UTF8
    $anchors = @{
        'synology-agent-script#0' = 'AI-facing capability is `synology-agent-script.ps1`'
        'synology-agent-script#1' = 'skills-drift'
        'synology-agent-script#2' = 'memory-update-index'
        'synology-agent-script#3' = 'skills-delete implementation note'
        'synology-agent-script#4' = 'synologyGitBackendPath'
        'synology-agent-script#5' = 'returns JSON: { name, version, actions[] }'
        'new:archive-move'        = 'archive-move implementation note'
        'new:guarded-replace'     = 'guarded-replace implementation note'
        'new:git-sync'            = 'git-sync-* implementation note'
    }
    foreach ($key in $anchors.Keys) {
        $needle = $anchors[$key]
        if (-not $skillContent.Contains($needle)) {
            Write-Host "FAIL: SKILL.md missing anchor for ${key}: $needle"
            $fail = $true
        } else {
            Write-Host "OK: SKILL.md anchor present for ${key}"
        }
    }
} else {
    Write-Host "FAIL: SKILL.md not found at $skillPath, cannot check bullet anchors"
    $fail = $true
}

if ($fail) {
    exit 1
}

Write-Host 'PASS: deployed SKILL.md + script match draft, fresh .basehash sidecars, all 6 bullets + new content anchors present'
exit 0
