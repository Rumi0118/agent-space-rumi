# nas-rev-sync-parser.ps1
# Pure parsing helper for synology-git-backend.ps1's nas-rev-sync action.
# Split into its own file so it is unit-testable without a live SSH round trip
# (dot-sourced both by the main script and by tests/nas-rev-sync.tests.ps1).
#
# The remote command that feeds this parser wraps each section in a
# START/END marker pair so the single SSH round trip's combined stdout can be
# split back into: porcelain dirty lines, HEAD sha, and the
# `git rev-list --left-right --count` ahead/behind line.

function ConvertTo-RevSyncResult {
    param(
        [Parameter(Mandatory)][string[]]$RawLines,
        [string]$Branch,
        [string]$UpstreamRemote
    )

    function Get-Section([string[]]$Lines, [string]$StartMarker, [string]$EndMarker) {
        $capturing = $false
        $out = @()
        foreach ($line in $Lines) {
            if ($line -eq $StartMarker) { $capturing = $true; continue }
            if ($line -eq $EndMarker)   { $capturing = $false; continue }
            if ($capturing) { $out += $line }
        }
        return $out
    }

    $dirtyFiles = @(Get-Section -Lines $RawLines -StartMarker 'DIRTY_START' -EndMarker 'DIRTY_END' | Where-Object { $_ -ne '' })
    $headLines  = @(Get-Section -Lines $RawLines -StartMarker 'HEAD_START'  -EndMarker 'HEAD_END'  | Where-Object { $_ -ne '' })
    $countLines = @(Get-Section -Lines $RawLines -StartMarker 'COUNT_START' -EndMarker 'COUNT_END' | Where-Object { $_ -ne '' })

    $upLines    = @(Get-Section -Lines $RawLines -StartMarker 'UPSTREAM_START' -EndMarker 'UPSTREAM_END' | Where-Object { $_ -ne '' })
    $countsUnknown = (@($RawLines | Where-Object { $_ -eq 'COUNT_UNKNOWN' }).Count -gt 0)

    $headSha = if ($headLines.Count -gt 0) { $headLines[-1] } else { '' }

    # upstream_sha is the bare tip sha. Older / raw shapes are tolerated: the `git ls-remote` line `<sha><TAB>refs/heads/<b>`, a
    # space-separated one, or the sha with the ref name glued on (what a quote-stripped ssh command printed, found by the b8 live run).
    $upstreamSha = ''
    if ($upLines.Count -gt 0) {
        $u = ([string]$upLines[-1]).Trim()
        if ($u -match '^([0-9a-fA-F]{40})') { $upstreamSha = $Matches[1] }
        else { $upstreamSha = ($u -split '\s+')[0] }
    }

    $ahead = 0
    $behind = 0
    if ($countLines.Count -gt 0 -and $countLines[-1] -match '^(\d+)\s+(\d+)$') {
        $ahead  = [int]$Matches[1]
        $behind = [int]$Matches[2]
    }

    if ($countsUnknown -and $upstreamSha -ne '' -and $upstreamSha -eq $headSha) {
        # the tip IS the NAS HEAD: its object is local, so the counts are exactly 0/0 and known
        $countsUnknown = $false
        $ahead = 0
        $behind = 0
    }
    if ($countsUnknown) {
        # the upstream tip object is not in the NAS repo (nothing was fetched): exact counts are unavailable. Report "not provably current".
        $ahead = 0
        $behind = 1
    }

    [ordered]@{
        branch          = $Branch
        upstream_remote = $UpstreamRemote
        head_sha        = $headSha
        dirty           = ($dirtyFiles.Count -gt 0)
        dirty_files     = $dirtyFiles
        ahead           = $ahead
        behind          = $behind
        upstream_sha    = $upstreamSha
        counts_known    = (-not $countsUnknown)
    }
}
