# ssh-stub.ps1 -- PowerShell functions named ssh and scp. Dot-sourced by the offline fixture wrapper in the child powershell
# that runs the backend: a function wins over an exe in command lookup, so the backend's `& ssh ...` / `& scp ...` run these.
# ssh: runs the "remote" command with the local Git bash. scp: copies files; remote paths /tmp/<x> map to the temp dir.
# Env: SGB_STUB_BASH (bash.exe), SGB_STUB_LOG (call log file), SGB_STUB_FAIL (ssh|scp = forced failure, exit 255).
#      SGB_STUB_FAIL_MATCH   regex: only an ssh whose remote command matches it fails (exit 255, "connection" stderr); the rest run.
#      SGB_STUB_STRIP_DQUOTES=1  drop every double quote from the remote command before running it: Windows PowerShell 5.1 passes
#                            a native argument without escaping embedded quotes, so the real ssh.exe sends the command with its double
#                            quotes gone (found by the b8 real publish: `printf "%s" "$o"` became `printf %s $o`).
#      SGB_STUB_STDERR       text: an ssh call whose remote command matches SGB_STUB_STDERR_MATCH (default: every call) runs
#                            normally but first writes this text to its stderr, like a real ssh printing a host-key warning.
#      SGB_STUB_FAIL_AFTER_MATCH  regex: an ssh whose remote command matches it RUNS to completion (its effect lands) and then reports
#                            exit 255, like a connection that dropped after the work was done (the "lost response" of SPEC section 4).
#                            SGB_STUB_FAIL_AFTER_TEXT is the stderr text it prints (default: a connection-timeout line).
#      SGB_STUB_HANG_MATCH   regex: an ssh whose remote command matches it never answers (sleeps 3600 s), like a dead NAS connection with no timeout.
#      SGB_STUB_HOOK_MATCH / SGB_STUB_HOOK_FILE  regex + ps1 path: the first ssh whose remote command matches runs the ps1 once (before the
#                            command itself), e.g. to make a sheet row appear while a drain is running.
#      The stderr is written by a NATIVE process inside the function, so the caller's `2>$null` / $ErrorActionPreference='Stop'
#      see it the way they see the real ssh.exe (a Console.Error write would not reproduce the PS 5.1 RemoteException).
function Add-StubLog([string]$s) { if ($env:SGB_STUB_LOG) { Add-Content -LiteralPath $env:SGB_STUB_LOG -Value ($s -replace "[\r\n]+", ' ') } }
function Write-StubNativeStderr([string]$s) { $t = ($s -replace '[^A-Za-z0-9 .:_-]', ' '); & cmd.exe /c "echo $t 1>&2"; $null = $LASTEXITCODE }
function ssh {
    $a = @($args); $i = 0
    while ($i -lt $a.Count -and ([string]$a[$i]).StartsWith('-')) { if (@('-o', '-p', '-i', '-l', '-F') -contains [string]$a[$i]) { $i += 2 } else { $i += 1 } }
    $i++   # user@host
    $cmd = (@($a[$i..($a.Count - 1)]) -join ' ')
    Add-StubLog "ssh $cmd"
    if ($env:SGB_STUB_HOOK_MATCH -and $env:SGB_STUB_HOOK_FILE -and $cmd -match $env:SGB_STUB_HOOK_MATCH -and -not (Test-Path -LiteralPath ($env:SGB_STUB_HOOK_FILE + '.done'))) {
        Set-Content -LiteralPath ($env:SGB_STUB_HOOK_FILE + '.done') -Value '1'
        & powershell -NoProfile -File $env:SGB_STUB_HOOK_FILE | Out-Null
    }
    if ($env:SGB_STUB_STRIP_DQUOTES -eq '1') { $cmd = $cmd.Replace('"', '') }
    if ($env:SGB_STUB_FAIL -eq 'ssh') { [Console]::Error.WriteLine('ssh stub: forced failure'); $global:LASTEXITCODE = 255; return }
    if ($env:SGB_STUB_FAIL_MATCH -and $cmd -match $env:SGB_STUB_FAIL_MATCH) { Write-StubNativeStderr 'ssh: connect to host stub port 22: Connection timed out'; $global:LASTEXITCODE = 255; return }
    if ($env:SGB_STUB_HANG_MATCH -and $cmd -match $env:SGB_STUB_HANG_MATCH) { Start-Sleep -Seconds 3600; return }
    if ($env:SGB_STUB_STDERR -and (-not $env:SGB_STUB_STDERR_MATCH -or $cmd -match $env:SGB_STUB_STDERR_MATCH)) { Write-StubNativeStderr $env:SGB_STUB_STDERR }
    $f = Join-Path ([IO.Path]::GetTempPath()) ('sgbstub-' + [guid]::NewGuid().ToString('N') + '.sh')
    [IO.File]::WriteAllText($f, $cmd + "`n", [Text.UTF8Encoding]::new($false))
    try { & $env:SGB_STUB_BASH ($f -replace '\\', '/'); $c = $LASTEXITCODE } finally { Remove-Item -LiteralPath $f -ErrorAction SilentlyContinue }
    $global:LASTEXITCODE = $c
    if ($env:SGB_STUB_FAIL_AFTER_MATCH -and $cmd -match $env:SGB_STUB_FAIL_AFTER_MATCH) {
        Write-StubNativeStderr $(if ($env:SGB_STUB_FAIL_AFTER_TEXT) { $env:SGB_STUB_FAIL_AFTER_TEXT } else { 'ssh: connection to stub lost after the command ran' })
        $global:LASTEXITCODE = 255
    }
}
function scp {
    $a = @($args); $i = 0
    while ($i -lt $a.Count -and ([string]$a[$i]).StartsWith('-')) { if (@('-o', '-P', '-i') -contains [string]$a[$i]) { $i += 2 } else { $i += 1 } }
    $src = [string]$a[$i]; $dst = [string]$a[$i + 1]
    Add-StubLog "scp $src $dst"
    if ($env:SGB_STUB_FAIL -eq 'scp') { [Console]::Error.WriteLine('scp stub: forced failure'); $global:LASTEXITCODE = 255; return }
    function Map([string]$s) {
        $m = [regex]::Match($s, '^[^@/\\]+@[^:]+:(/tmp/.*)$')
        if ($m.Success) { return (Join-Path ([IO.Path]::GetTempPath()) ($m.Groups[1].Value.Substring(5) -replace '/', '\')) }
        return $s
    }
    try {
        $to = Map $dst
        New-Item -ItemType Directory -Path (Split-Path $to -Parent) -ErrorAction SilentlyContinue | Out-Null
        # local and "remote" share one file system: a source that already is the destination (e.g. /tmp/x == %TEMP%\x) is a no-op
        if ([IO.Path]::GetFullPath((Map $src)) -ne [IO.Path]::GetFullPath($to)) { Copy-Item -LiteralPath (Map $src) -Destination $to -ErrorAction Stop }
        $global:LASTEXITCODE = 0
    } catch { [Console]::Error.WriteLine("scp stub: $_"); $global:LASTEXITCODE = 1 }
}
