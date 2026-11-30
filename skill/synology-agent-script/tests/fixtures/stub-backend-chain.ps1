# stub-backend-chain.ps1 -- offline stand-in for synology-git-backend.ps1, used by the publish-chain cases of
# git-sync-upload-ahead.tests.ps1 (lagging-main-tree-merge-ff, diverged-rebase-publish, align-to-published-tip,
# unpublished-local-commit-kept, merge-ff-refused-stops). It models the real topology with two bare repos:
#   GSUA_STUB_UPSTREAM_GIT  the true upstream
#   GSUA_STUB_NAS_GIT       the NAS main tree (the clone's origin); it lags upstream after a -TempWorktree publish
# Every call appends one line to $GSUA_STUB_CAPTURE_DIR/actions.log: <action>|branch=..|base=..|commit=..|temp=..
# Env switches: GSUA_STUB_MERGEFF_FAIL=1 (merge-ff exits 1 like a refusal on a dirty main tree),
#               GSUA_STUB_RECORD_FAIL=1 (record-note exits 1, like a sheet that cannot be written),
#               GSUA_STUB_UPLOAD_FAIL=1 (sync-upload-ahead exits 1 like a backend upload failure; no record-note must follow),
#               GSUA_STUB_COMMIT_CLONE=<clone> (after an upload, make one extra empty commit in that clone, like a peer session).
param(
    [string]$Action,
    [string]$RemoteHost,
    [int]$Port,
    [string]$SshUser,
    [string]$SshKey,
    [string]$RemoteRoot,
    [string]$FileMapFile,
    [string]$DeletePaths,
    [string]$Message,
    [string]$MessageFile,
    [switch]$Force,
    [string]$BaseCommit,
    [switch]$TempWorktree,
    [string]$BranchName,
    [string]$Commit,
    [string]$Summary,
    [string]$Detail,
    [string]$Result
)
$ErrorActionPreference = 'Stop'
$nas = $env:GSUA_STUB_NAS_GIT
$up = $env:GSUA_STUB_UPSTREAM_GIT
$cap = $env:GSUA_STUB_CAPTURE_DIR
New-Item -ItemType Directory -Path $cap -Force | Out-Null
Add-Content -Path (Join-Path $cap 'actions.log') -Value ('{0}|branch={1}|base={2}|commit={3}|temp={4}|result={5}' -f $Action, $BranchName, $BaseCommit, $Commit, $TempWorktree.IsPresent, $Result)

function Invoke-GitQ {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $o = & git @args 2>&1; $script:gitExit = $LASTEXITCODE } finally { $ErrorActionPreference = $prev }
    return $o
}
function Get-Tip([string]$gitDir) { return ("$(Invoke-GitQ --git-dir $gitDir rev-parse --verify refs/heads/master | Select-Object -Last 1)").Trim() }

switch ($Action) {
    'nas-rev-sync' {
        $head = Get-Tip $nas
        $tip = Get-Tip $up
        $null = Invoke-GitQ --git-dir $up cat-file -e "$head^{commit}"
        $ahead = if ($script:gitExit -eq 0) { 0 } else { 1 }
        Write-Output ((@{ dirty = $false; dirty_files = @(); head_sha = $head; upstream_sha = $tip; ahead = $ahead; behind = 0; counts_known = $true } | ConvertTo-Json -Compress))
        exit 0
    }
    'merge-ff' {
        if ($env:GSUA_STUB_MERGEFF_FAIL) { Write-Output 'stub merge-ff: refused, the main tree has uncommitted tracked changes (peer files)'; exit 1 }
        $tip = Get-Tip $up
        $null = Invoke-GitQ --git-dir $nas fetch -q $up 'refs/heads/master:refs/stub/upstream'
        $null = Invoke-GitQ --git-dir $nas update-ref refs/heads/master $tip
        Write-Output "stub merge-ff: main tree HEAD is now $tip"
        exit 0
    }
    'verify-published' {
        $null = Invoke-GitQ --git-dir $up merge-base --is-ancestor $Commit refs/heads/master
        if ($script:gitExit -ne 0) { Write-Output 'NOT PUSHED TO UPSTREAM'; exit 1 }
        Write-Output "stub verify-published: $Commit is on upstream"
        exit 0
    }
    'sync-upload-ahead' {
        if ($env:GSUA_STUB_UPLOAD_FAIL) { Write-Output 'stub sync-upload-ahead: upload failed'; exit 1 }
        $work = Join-Path ([IO.Path]::GetTempPath()) ('gsua-stub-wt-' + [Guid]::NewGuid().ToString('N'))
        try {
            $null = Invoke-GitQ clone -q $up $work
            $null = Invoke-GitQ -C $work config user.email stub@example.com
            $null = Invoke-GitQ -C $work config user.name stub
            $null = Invoke-GitQ -C $work config core.autocrlf false
            if ($FileMapFile -and (Test-Path $FileMapFile)) {
                foreach ($e in @(ConvertFrom-Json -InputObject ([IO.File]::ReadAllText($FileMapFile, [Text.Encoding]::UTF8)))) {
                    $dest = Join-Path $work $e.remote
                    New-Item -ItemType Directory -Path (Split-Path -Parent $dest) -Force | Out-Null
                    [IO.File]::WriteAllBytes($dest, [IO.File]::ReadAllBytes($e.local))
                }
            }
            if ($DeletePaths) { foreach ($d in ($DeletePaths -split ',')) { if ($d) { $null = Invoke-GitQ -C $work rm -q -f -- $d } } }
            $null = Invoke-GitQ -C $work add -A
            $null = Invoke-GitQ -C $work commit -q -F $MessageFile
            $null = Invoke-GitQ -C $work push -q origin HEAD:master
            $sha = ("$(Invoke-GitQ -C $work rev-parse HEAD | Select-Object -Last 1)").Trim()
        } finally { Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue }
        if ($TempWorktree) {
            Write-Output "PUBLISHED sha: $sha (upstream branch master)"
        } else {
            $null = Invoke-GitQ --git-dir $nas fetch -q $up 'refs/heads/master:refs/stub/upstream'
            $null = Invoke-GitQ --git-dir $nas update-ref refs/heads/master $sha
        }
        if ($env:GSUA_STUB_COMMIT_CLONE) {
            $null = Invoke-GitQ -C $env:GSUA_STUB_COMMIT_CLONE -c user.email=peer@example.com -c user.name=peer commit -q --allow-empty -m 'peer commit made while the upload ran'
        }
        Write-Output "OK stub sync-upload-ahead: $sha"
        exit 0
    }
    'record-note' {
        Add-Content -Path (Join-Path $cap 'notes.log') -Value (((@($Result, $Summary, $Detail) -join [string][char]9) -replace "`r|`n", ' '))
        if ($env:GSUA_STUB_RECORD_FAIL) { Write-Output 'stub record-note: refused'; exit 1 }
        Write-Output "stub record-note: $Result"
        exit 0
    }
    default { Write-Output "stub: unsupported action $Action"; exit 9 }
}
