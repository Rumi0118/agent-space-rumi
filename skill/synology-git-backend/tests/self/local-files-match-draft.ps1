#requires -Version 5.1
# Regression check: locally deployed README.md / SKILL.md / synology-git-backend.ps1
# are byte-identical (after LF normalization) to the approved merge drafts, and each
# file's .basehash sidecar is refreshed to match the new content.
$ErrorActionPreference = 'Stop'

$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$draftRoot = 'C:\ClaudeCode\tmp\item51-merge-draft'

$pairs = @(
    @{ Local = Join-Path $assetRoot 'README.md'; Draft = Join-Path $draftRoot 'draft_synology-git-backend_README.md' },
    @{ Local = Join-Path $assetRoot 'SKILL.md'; Draft = Join-Path $draftRoot 'draft_synology-git-backend_SKILL.md' },
    @{ Local = Join-Path $assetRoot 'synology-git-backend.ps1'; Draft = Join-Path $draftRoot 'draft_synology-git-backend.ps1' }
)

function Get-NormalizedBytes {
    param([string]$Path)
    $bytes = [System.IO.File]::ReadAllBytes($Path)
    # Strip UTF-8 BOM if present, normalize CRLF -> LF for comparison.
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

if ($fail) {
    exit 1
}

Write-Host 'PASS: all 3 local files match draft and have fresh .basehash sidecars'
exit 0
