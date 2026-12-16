# offline-fixture.ps1 -- shared fixture for the OFFLINE tests of synology-git-backend (SPEC section 8).
# Dot-source it:   . (Join-Path $PSScriptRoot 'fixtures\offline-fixture.ps1')
#
# Builds, under one temp directory (no network, nothing outside it):
#   upstream.git  bare repo       = the real upstream (second hop)
#   nas           non-bare clone  = the NAS main working tree; its path (as /tmp/<id>/nas) is the backend's -RemoteRoot
#   clone         non-bare clone  = the caller's local clone
# The backend runs in a child powershell whose ssh/scp are the stub functions of ssh-stub.ps1 (remote command run with
# the local Git bash, scp = file copy), so nothing needs a NAS, a key or a network. Every stub call is appended to a log.
# ASCII only. PS 5.1 compatible.

$script:SgbOfflineGitBash = $null
function Get-OfflineGitBash {
    if ($script:SgbOfflineGitBash) { return $script:SgbOfflineGitBash }
    $c = @()
    $g = Get-Command git.exe -ErrorAction SilentlyContinue
    if ($g) {
        $gitRoot = Split-Path (Split-Path $g.Source -Parent) -Parent
        $c += (Join-Path $gitRoot 'usr\bin\bash.exe'); $c += (Join-Path (Split-Path $gitRoot -Parent) 'usr\bin\bash.exe')
    }
    $c += 'C:\Program Files\Git\usr\bin\bash.exe'
    $b = $c | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
    if (-not $b) { throw 'offline fixture: Git bash (usr\bin\bash.exe) not found' }
    $script:SgbOfflineGitBash = $b
    return $b
}

function Invoke-OfflineGit {
    # run git in $Dir; return output lines; throw on non-zero exit
    param([Parameter(Mandatory)][string]$Dir, [Parameter(Mandatory, ValueFromRemainingArguments)][string[]]$GitArgs)
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $o = & git -C $Dir @GitArgs 2>&1 | ForEach-Object { "$_" }; $code = $LASTEXITCODE } finally { $ErrorActionPreference = $prev }
    if ($code -ne 0) { throw "git $($GitArgs -join ' ') failed in $Dir (exit $code): $($o -join ' | ')" }
    return @($o)
}

function New-OfflineFixture {
    # -SeedFiles: path -> content, committed on master of the upstream before the two clones are made.
    param([hashtable]$SeedFiles = @{ 'README.md' = "seed`n" }, [string]$Name = 'fx')
    $id = "sgb-offline-$Name-" + [guid]::NewGuid().ToString('N').Substring(0, 8)
    $root = Join-Path ([IO.Path]::GetTempPath().TrimEnd('\')) $id
    New-Item -ItemType Directory -Path $root | Out-Null
    $up = Join-Path $root 'upstream.git'; $nas = Join-Path $root 'nas'; $clone = Join-Path $root 'clone'; $seed = Join-Path $root 'seed'
    Invoke-OfflineGit $root init -q --bare 'upstream.git' | Out-Null
    Invoke-OfflineGit $root init -q 'seed' | Out-Null
    Invoke-OfflineGit $seed checkout -q -b master | Out-Null
    Invoke-OfflineGit $seed config user.email 'fixture@test.invalid' | Out-Null
    Invoke-OfflineGit $seed config user.name 'fixture' | Out-Null
    Invoke-OfflineGit $seed config core.autocrlf false | Out-Null
    foreach ($k in $SeedFiles.Keys) {
        $p = Join-Path $seed $k; New-Item -ItemType Directory -Force -Path (Split-Path $p -Parent) | Out-Null
        [IO.File]::WriteAllText($p, [string]$SeedFiles[$k], [Text.UTF8Encoding]::new($false))
    }
    Invoke-OfflineGit $seed add -A | Out-Null
    Invoke-OfflineGit $seed commit -q -m 'seed' | Out-Null
    Invoke-OfflineGit $seed push -q $up master | Out-Null
    Invoke-OfflineGit $up symbolic-ref HEAD refs/heads/master | Out-Null
    Invoke-OfflineGit $root -c core.autocrlf=false clone -q $up 'nas' | Out-Null
    Invoke-OfflineGit $root -c core.autocrlf=false clone -q $up 'clone' | Out-Null
    foreach ($d in @($nas, $clone)) {
        Invoke-OfflineGit $d config user.email 'fixture@test.invalid' | Out-Null
        Invoke-OfflineGit $d config user.name 'fixture' | Out-Null
        Invoke-OfflineGit $d config core.autocrlf false | Out-Null
    }
    $key = Join-Path $root 'id_stub'
    [IO.File]::WriteAllText($key, "stub key, never used`n")
    [pscustomobject]@{
        Root = $root; Upstream = $up; Nas = $nas; Clone = $clone; Key = $key
        Log = (Join-Path $root 'stub.log'); RemoteRoot = "/tmp/$id/nas"
    }
}

function Invoke-FixtureBackend {
    # Run the backend in a child powershell with the ssh/scp stubs. Returns @{ExitCode; Output}.
    # -BackendArgs: extra backend arguments as tokens, e.g. @('-Paths','a.txt','-Message','m','-DryRun'). A token that
    # starts with '-' is passed as a parameter name, any other token as a single-quoted value.
    # -Env: extra environment variables for the child (e.g. @{ SGB_STUB_FAIL = 'ssh' }; SGB_STUB_FAIL_MATCH / SGB_STUB_STDERR /
    #       SGB_STUB_STDERR_MATCH inject a selective ssh failure or ssh stderr output, see ssh-stub.ps1).
    param(
        [Parameter(Mandatory)]$Fixture,
        [Parameter(Mandatory)][string]$Backend,
        [Parameter(Mandatory)][string]$Action,
        [string[]]$BackendArgs = @(),
        [hashtable]$Env = @{}
    )
    $stub = Join-Path $PSScriptRoot 'ssh-stub.ps1'
    $q = { param($s) "'" + ($s -replace "'", "''") + "'" }
    $tokens = @($BackendArgs | ForEach-Object { if ($_ -match '^-[A-Za-z]') { $_ } else { & $q $_ } })
    # b12: audit logs go to a per-fixture file (removed with the fixture), never into the asset directory next to the backend;
    # a caller that passes its own -AuditLogPath keeps it. Without this, every publish/write run appended to the gitignored
    # ~*-audit.log files in the asset directory, so a concurrent run-self-tests saw the directory change and went RED.
    $auditArg = if (@($BackendArgs) -contains '-AuditLogPath') { '' } else { " -AuditLogPath $(& $q (Join-Path $Fixture.Root 'audit.log'))" }
    $line = "& $(& $q $Backend) -Action $Action -RemoteHost nas.test.invalid -Port 22 -SshUser stub -SshKey $(& $q $Fixture.Key) -RemoteRoot $(& $q $Fixture.RemoteRoot)$auditArg " + ($tokens -join ' ')
    $wrap = Join-Path $Fixture.Root ('wrap-' + [guid]::NewGuid().ToString('N').Substring(0, 6) + '.ps1')
    [IO.File]::WriteAllText($wrap, ". $(& $q $stub)`n$line`nexit `$LASTEXITCODE`n", [Text.UTF8Encoding]::new($true))
    # The git queue sheet (git-queue-sheet.ps1) is off in every fixture run unless the test passes SGB_QUEUE or
    # SGB_QUEUE_FAKE_FILE in -Env, so no offline test ever reaches the real spreadsheet.
    $queueNames = @('SGB_QUEUE', 'SGB_QUEUE_SHEET', 'SGB_QUEUE_TAB', 'SGB_QUEUE_CLI', 'SGB_QUEUE_FAKE_FILE', 'SGB_QUEUE_FAKE_FAIL', 'SGB_QUEUE_FAKE_HANG', 'SGB_QUEUE_POLL_SEC', 'SGB_QUEUE_BACKLOG')
    $names = @('SGB_STUB_BASH', 'SGB_STUB_LOG', 'SGB_STUB_FAIL', 'SGB_STUB_FAIL_MATCH', 'SGB_STUB_STDERR', 'SGB_STUB_STDERR_MATCH', 'SGB_STUB_FAIL_AFTER_MATCH', 'SGB_STUB_FAIL_AFTER_TEXT', 'SGB_STUB_HANG_MATCH') + $queueNames + @($Env.Keys)
    $saved = @{}; foreach ($n in $names) { $saved[$n] = [Environment]::GetEnvironmentVariable($n, 'Process') }
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try {
        $env:SGB_STUB_BASH = Get-OfflineGitBash
        $env:SGB_STUB_LOG = $Fixture.Log
        foreach ($n in @('SGB_STUB_HANG_MATCH', 'SGB_STUB_FAIL', 'SGB_STUB_FAIL_MATCH', 'SGB_STUB_STDERR', 'SGB_STUB_STDERR_MATCH', 'SGB_STUB_FAIL_AFTER_MATCH', 'SGB_STUB_FAIL_AFTER_TEXT')) { [Environment]::SetEnvironmentVariable($n, $null, 'Process') }
        foreach ($n in $queueNames) { [Environment]::SetEnvironmentVariable($n, $null, 'Process') }
        if (-not ($Env.ContainsKey('SGB_QUEUE') -or $Env.ContainsKey('SGB_QUEUE_FAKE_FILE'))) { $env:SGB_QUEUE = 'off' }
        foreach ($k in $Env.Keys) { [Environment]::SetEnvironmentVariable($k, [string]$Env[$k], 'Process') }
        $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $wrap 2>&1 | ForEach-Object { "$_" }
        $code = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prev
        foreach ($n in $names) { [Environment]::SetEnvironmentVariable($n, $saved[$n], 'Process') }
    }
    [pscustomobject]@{ ExitCode = $code; Output = @($out) }
}

function Get-FixtureStubCalls { param($Fixture) if (Test-Path -LiteralPath $Fixture.Log) { return @(Get-Content -LiteralPath $Fixture.Log) } else { return @() } }

function Remove-OfflineFixture {
    param($Fixture)
    if ($Fixture -and $Fixture.Root -and (Test-Path -LiteralPath $Fixture.Root) -and ((Split-Path $Fixture.Root -Leaf) -like 'sgb-offline-*')) {
        Get-ChildItem -LiteralPath $Fixture.Root -Recurse -Force -ErrorAction SilentlyContinue | ForEach-Object { if ($_.Attributes -band [IO.FileAttributes]::ReadOnly) { $_.Attributes = 'Normal' } }
        Remove-Item -LiteralPath $Fixture.Root -Recurse -Force -ErrorAction SilentlyContinue
    }
}
