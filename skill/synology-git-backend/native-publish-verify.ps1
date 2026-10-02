#requires -Version 5.1
<#
.SYNOPSIS
    Native ssh/scp-only publish + verify companion to synology-git-backend.ps1.

.DESCRIPTION
    Bypasses synology-git-backend.ps1's own write/publish/list/status actions entirely.
    Exists because that wrapper's self-reported success, when invoked through Git-Bash,
    has repeatedly proven unreliable due to MSYS argv path mangling (see the
    synology-git-backend-msys-path-mangling-false-success memory/wiki entry) -- so this
    script never trusts a wrapper's own report, and never reports its own success without
    independently verifying the remote filesystem/git state via plain ssh/scp subprocess
    calls and sha256 comparison.

.PARAMETER Action
    write-verify-publish | verify-publish

.EXAMPLE
    native-publish-verify.ps1 -Action write-verify-publish -LocalFile C:\tmp\README.md `
        -RemoteRoot /home/jenkins/agent-space-rumi/skill/synology-git-backend `
        -RemotePath README.md -CommitMessage "docs: update README"

.EXAMPLE
    native-publish-verify.ps1 -Action verify-publish `
        -RemoteRoot /home/jenkins/agent-space-rumi -ExpectCommit 3029fb4 `
        -ExpectTrailer "Co-Authored-By: Claude Sonnet 5" `
        -ExpectStatPattern "todo-native-ssh-postpublish"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('write-verify-publish', 'verify-publish')]
    [string]$Action,

    [string]$RemoteHost = 'rumi725p.synology.me',
    [int]$Port = 23231,
    [string]$SshUser = 'root',
    [string]$SshKey = 'C:\Users\User\.ssh\id_ed25519',

    [Parameter(Mandatory = $true)]
    [string]$RemoteRoot,

    # write-verify-publish
    [string]$LocalFile,
    [string]$RemotePath,
    [string]$CommitMessage,

    # verify-publish
    [string]$ExpectCommit,
    [string]$ExpectTrailer,
    [string]$ExpectStatPattern
)

$ErrorActionPreference = 'Stop'

function Invoke-RemoteGit {
    param([Parameter(Mandatory = $true)][string]$RemoteCommand)

    $sshArgs = @(
        '-p', $Port, '-i', $SshKey,
        "$SshUser@$RemoteHost",
        $RemoteCommand
    )
    $prevNoPathConv = $env:MSYS_NO_PATHCONV
    $prevArgConvExcl = $env:MSYS2_ARG_CONV_EXCL
    $env:MSYS_NO_PATHCONV = '1'
    $env:MSYS2_ARG_CONV_EXCL = '*'
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $stdout = & ssh @sshArgs 2>&1
        $exitCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prevEap
        $env:MSYS_NO_PATHCONV = $prevNoPathConv
        $env:MSYS2_ARG_CONV_EXCL = $prevArgConvExcl
    }
    [pscustomobject]@{
        ExitCode = $exitCode
        Stdout   = ($stdout -join "`n")
    }
}

function Invoke-ScpUpload {
    param([Parameter(Mandatory = $true)][string]$Local, [Parameter(Mandatory = $true)][string]$RemoteTarget)

    $scpArgs = @('-P', $Port, '-i', $SshKey, $Local, "$SshUser@${RemoteHost}:$RemoteTarget")
    $prevNoPathConv = $env:MSYS_NO_PATHCONV
    $prevArgConvExcl = $env:MSYS2_ARG_CONV_EXCL
    $env:MSYS_NO_PATHCONV = '1'
    $env:MSYS2_ARG_CONV_EXCL = '*'
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $out = & scp @scpArgs 2>&1
        $exitCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prevEap
        $env:MSYS_NO_PATHCONV = $prevNoPathConv
        $env:MSYS2_ARG_CONV_EXCL = $prevArgConvExcl
    }
    [pscustomobject]@{ ExitCode = $exitCode; Output = ($out -join "`n") }
}

function Write-StepResult {
    param([int]$Step, [string]$Label, [bool]$Ok, [string]$Detail)
    $tag = if ($Ok) { '[OK]' } else { '[FAIL]' }
    Write-Host "$tag Step ${Step}: $Label"
    if ($Detail) { Write-Host $Detail }
}

function Invoke-WriteVerifyPublish {
    if (-not $LocalFile -or -not $RemotePath -or -not $CommitMessage) {
        Write-Host 'RESULT: FAILED (step 0 - missing -LocalFile/-RemotePath/-CommitMessage)'
        exit 10
    }
    if (-not (Test-Path -LiteralPath $LocalFile)) {
        Write-StepResult -Step 0 -Label 'local file exists' -Ok $false -Detail "not found: $LocalFile"
        Write-Host 'RESULT: FAILED (step 0)'
        exit 10
    }

    $remoteTargetPath = "$RemoteRoot/$RemotePath"

    # Step 1: baseline check
    $baseline = Invoke-RemoteGit -RemoteCommand "cd $RemoteRoot && git status --porcelain=v1"
    if ($baseline.ExitCode -ne 0) {
        Write-StepResult -Step 1 -Label 'baseline status check' -Ok $false -Detail $baseline.Stdout
        Write-Host 'RESULT: FAILED (step 1)'
        exit 1
    }
    Write-StepResult -Step 1 -Label 'baseline status check' -Ok $true -Detail $baseline.Stdout

    # Step 2: upload
    $upload = Invoke-ScpUpload -Local $LocalFile -RemoteTarget $remoteTargetPath
    if ($upload.ExitCode -ne 0) {
        Write-StepResult -Step 2 -Label 'scp upload' -Ok $false -Detail $upload.Output
        Write-Host 'RESULT: FAILED (step 2)'
        exit 2
    }
    Write-StepResult -Step 2 -Label 'scp upload' -Ok $true -Detail $upload.Output

    # Step 3: sha256 verify
    $localHash = (Get-FileHash -LiteralPath $LocalFile -Algorithm SHA256).Hash.ToLowerInvariant()
    $remoteHashResult = Invoke-RemoteGit -RemoteCommand "sha256sum $remoteTargetPath"
    if ($remoteHashResult.ExitCode -ne 0) {
        Write-StepResult -Step 3 -Label 'sha256 verify' -Ok $false -Detail $remoteHashResult.Stdout
        Write-Host 'RESULT: FAILED (step 3)'
        exit 3
    }
    $remoteHash = ($remoteHashResult.Stdout -split '\s+')[0].ToLowerInvariant()
    if ($remoteHash -ne $localHash) {
        Write-StepResult -Step 3 -Label 'sha256 verify' -Ok $false -Detail "local=$localHash remote=$remoteHash"
        Write-Host 'RESULT: FAILED (step 3)'
        exit 3
    }
    Write-StepResult -Step 3 -Label 'sha256 verify' -Ok $true -Detail "local=$localHash remote=$remoteHash"

    # Step 4: commit + push
    $escapedMessage = $CommitMessage -replace "'", "'\\''"
    $commitCmd = "cd $RemoteRoot && git add -- $RemotePath && git commit -m '$escapedMessage' -- $RemotePath && git push origin HEAD"
    $commit = Invoke-RemoteGit -RemoteCommand $commitCmd
    if ($commit.ExitCode -ne 0) {
        Write-StepResult -Step 4 -Label 'commit + push' -Ok $false -Detail $commit.Stdout
        Write-Host 'RESULT: FAILED (step 4)'
        exit 4
    }
    Write-StepResult -Step 4 -Label 'commit + push' -Ok $true -Detail $commit.Stdout

    # Step 5: post-check
    $postCheck = Invoke-RemoteGit -RemoteCommand "cd $RemoteRoot && git status --porcelain=v1 && echo '---log---' && git log -1 --stat"
    if ($postCheck.ExitCode -ne 0) {
        Write-StepResult -Step 5 -Label 'post-check' -Ok $false -Detail $postCheck.Stdout
        Write-Host 'RESULT: FAILED (step 5)'
        exit 5
    }
    $statusPart = ($postCheck.Stdout -split '---log---')[0]
    $dirtyForTarget = ($statusPart -split "`n") | Where-Object { $_ -match [regex]::Escape($RemotePath) }
    if ($dirtyForTarget) {
        Write-StepResult -Step 5 -Label 'post-check' -Ok $false -Detail "target path still shows as dirty:`n$dirtyForTarget"
        Write-Host 'RESULT: FAILED (step 5)'
        exit 5
    }
    Write-StepResult -Step 5 -Label 'post-check' -Ok $true -Detail $postCheck.Stdout

    Write-Host 'RESULT: VERIFIED'
    exit 0
}

function Invoke-VerifyPublish {
    if (-not $ExpectCommit) {
        Write-Host 'RESULT: FAILED (step 0 - missing -ExpectCommit)'
        exit 10
    }

    $cmd = "cd $RemoteRoot && git log --oneline -3 && echo '---SEP1---' && git show -s --format='%H%n%B' $ExpectCommit && echo '---SEP2---' && git show --numstat --format='' $ExpectCommit"
    $result = Invoke-RemoteGit -RemoteCommand $cmd
    if ($result.ExitCode -ne 0) {
        Write-Host '[FAIL] could not read remote git state'
        Write-Host $result.Stdout
        Write-Host 'RESULT: FAILED (step 0)'
        exit 1
    }

    # NOTE: git's human-readable --stat truncates long file paths with a leading
    # "..." when run non-interactively (observed directly during this script's own
    # Execute-phase test run) -- --numstat is untruncated/machine-readable and is
    # used here instead for exact pattern matching.
    $parts = $result.Stdout -split '---SEP1---'
    $logOneline = $parts[0]
    $rest = $parts[1] -split '---SEP2---'
    $showOutput = $rest[0]
    $statOutput = $rest[1]

    $allOk = $true

    # HEAD check -- strict: ExpectCommit must be the CURRENT HEAD, not merely an
    # existing commit somewhere in history. This is the whole point of the check
    # (did the push actually advance the branch to this commit); a lenient fallback
    # that accepts any resolvable commit would silently mask a "push didn't land /
    # landed on the wrong branch" failure as a false OK (caught via this script's
    # own Execute-phase test: ExpectCommit was 3 commits behind HEAD by the time the
    # test ran, and an earlier fallback-based version still reported [OK]).
    $firstLine = ($logOneline -split "`n" | Where-Object { $_.Trim() -ne '' })[0]
    $headHash = ($firstLine -split '\s+')[0]
    $headOk = $headHash -and $headHash.StartsWith($ExpectCommit.Substring(0, [Math]::Min(7, $ExpectCommit.Length)))
    Write-Host "$(if ($headOk) {'[OK]'} else {'[FAIL]'}) HEAD/commit hash: expected prefix '$ExpectCommit', log head line: '$firstLine'"
    if (-not $headOk) { $allOk = $false }

    # Trailer check
    if ($ExpectTrailer) {
        $trailerOk = $showOutput -match [regex]::Escape($ExpectTrailer)
        Write-Host "$(if ($trailerOk) {'[OK]'} else {'[FAIL]'}) commit trailer contains '$ExpectTrailer'"
        if (-not $trailerOk) { $allOk = $false }
    }

    # Diff stat check
    if ($ExpectStatPattern) {
        $statOk = $statOutput -match $ExpectStatPattern
        Write-Host "$(if ($statOk) {'[OK]'} else {'[FAIL]'}) diff --numstat matches pattern '$ExpectStatPattern'"
        if (-not $statOk) { $allOk = $false }
    }

    if ($allOk) {
        Write-Host 'RESULT: VERIFIED'
        exit 0
    } else {
        Write-Host 'RESULT: MISMATCH'
        exit 6
    }
}

switch ($Action) {
    'write-verify-publish' { Invoke-WriteVerifyPublish }
    'verify-publish' { Invoke-VerifyPublish }
}
