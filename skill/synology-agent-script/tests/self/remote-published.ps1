#requires -Version 5.1
# Regression check: the 2 landed synology-agent-script files (SKILL.md,
# script/synology-agent-script.ps1) are each published on the NAS claude-skills remote
# at the expected commit, with the mandatory Co-Authored-By trailer. Checks "most recent
# commit that touched this path" rather than strict current-HEAD, since these 2 files are
# published via 2 sequential commits -- only the last is literally HEAD by the time both
# are checked together; the per-path check below is the correct invariant.
$ErrorActionPreference = 'Stop'

$RemoteHost = 'rumi725p.synology.me'
$Port = 23231
$SshUser = 'root'
$SshKey = 'C:\Users\Synology\.ssh\id_ed25519'
$RemoteRoot = '/home/jenkins/claude-skills'

$expected = @(
    @{ Path = '03-skills/tools/synology-agent-script/SKILL.md'; Sha = 'd038974776ec93abea38e0be34fd84b614f3adff' },
    @{ Path = '03-skills/tools/synology-agent-script/script/synology-agent-script.ps1'; Sha = '12fee505fa1013e6c26db786fdee64c8f547c5b6' }
)

function Invoke-RemoteCmd {
    param([string]$RemoteCommand)
    $prevNoPathConv = $env:MSYS_NO_PATHCONV
    $prevArgConvExcl = $env:MSYS2_ARG_CONV_EXCL
    $env:MSYS_NO_PATHCONV = '1'
    $env:MSYS2_ARG_CONV_EXCL = '*'
    try {
        $sshArgs = @('-p', $Port, '-i', $SshKey, "$SshUser@$RemoteHost", $RemoteCommand)
        $out = & ssh @sshArgs 2>&1
        $code = $LASTEXITCODE
    } finally {
        $env:MSYS_NO_PATHCONV = $prevNoPathConv
        $env:MSYS2_ARG_CONV_EXCL = $prevArgConvExcl
    }
    [pscustomobject]@{ ExitCode = $code; Stdout = ($out -join "`n") }
}

$fail = $false

foreach ($item in $expected) {
    $cmd = "cd $RemoteRoot && git log -1 --format='%H|%B' -- $($item.Path)"
    $result = Invoke-RemoteCmd -RemoteCommand $cmd
    if ($result.ExitCode -ne 0) {
        Write-Host "FAIL: could not read remote git log for $($item.Path): $($result.Stdout)"
        $fail = $true
        continue
    }
    $sepIdx = $result.Stdout.IndexOf('|')
    if ($sepIdx -lt 0) {
        Write-Host "FAIL: unexpected git log output for $($item.Path): $($result.Stdout)"
        $fail = $true
        continue
    }
    $actualSha = $result.Stdout.Substring(0, $sepIdx)
    $commitBody = $result.Stdout.Substring($sepIdx + 1)

    if ($actualSha -ne $item.Sha) {
        Write-Host "FAIL: $($item.Path) latest commit is $actualSha, expected $($item.Sha)"
        $fail = $true
    } else {
        Write-Host "OK: $($item.Path) latest commit matches $($item.Sha)"
    }

    if ($commitBody -notmatch [regex]::Escape('Co-Authored-By: Claude Sonnet 5')) {
        Write-Host "FAIL: $($item.Path) commit $actualSha missing Co-Authored-By trailer"
        $fail = $true
    } else {
        Write-Host "OK: $($item.Path) commit $actualSha has Co-Authored-By trailer"
    }
}

if ($fail) {
    exit 1
}

Write-Host 'PASS: all 2 synology-agent-script files published to NAS claude-skills at expected commits with trailer'
exit 0
