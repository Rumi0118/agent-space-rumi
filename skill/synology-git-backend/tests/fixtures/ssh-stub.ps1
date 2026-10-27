# ssh-stub.ps1 -- PowerShell functions named ssh and scp. Dot-sourced by the offline fixture wrapper in the child powershell
# that runs the backend: a function wins over an exe in command lookup, so the backend's `& ssh ...` / `& scp ...` run these.
# ssh: runs the "remote" command with the local Git bash. scp: copies files; remote paths /tmp/<x> map to the temp dir.
# Env: SGB_STUB_BASH (bash.exe), SGB_STUB_LOG (call log file), SGB_STUB_FAIL (ssh|scp = forced failure, exit 255).
function Add-StubLog([string]$s) { if ($env:SGB_STUB_LOG) { Add-Content -LiteralPath $env:SGB_STUB_LOG -Value ($s -replace "[\r\n]+", ' ') } }
function ssh {
    $a = @($args); $i = 0
    while ($i -lt $a.Count -and ([string]$a[$i]).StartsWith('-')) { if (@('-o', '-p', '-i', '-l', '-F') -contains [string]$a[$i]) { $i += 2 } else { $i += 1 } }
    $i++   # user@host
    $cmd = (@($a[$i..($a.Count - 1)]) -join ' ')
    Add-StubLog "ssh $cmd"
    if ($env:SGB_STUB_FAIL -eq 'ssh') { [Console]::Error.WriteLine('ssh stub: forced failure'); $global:LASTEXITCODE = 255; return }
    $f = Join-Path ([IO.Path]::GetTempPath()) ('sgbstub-' + [guid]::NewGuid().ToString('N') + '.sh')
    [IO.File]::WriteAllText($f, $cmd + "`n", [Text.UTF8Encoding]::new($false))
    try { & $env:SGB_STUB_BASH ($f -replace '\\', '/'); $c = $LASTEXITCODE } finally { Remove-Item -LiteralPath $f -ErrorAction SilentlyContinue }
    $global:LASTEXITCODE = $c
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
