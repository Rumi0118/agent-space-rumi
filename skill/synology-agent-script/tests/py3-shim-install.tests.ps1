# py3-shim-install.tests.ps1
# Mode: Offline
# Offline scenarios for synology-agent-script v1.14.0 action py3-shim-install (Contract criteria 1-5).
#   A1  describe lists py3-shim-install, version v1.14.0
#   B1  install into a temp ShimDir -> ok, python3 and python exist, JSON has shim_dir and python_home
#   B2  Git Bash with only the shim dir first on PATH and PYTHONHOME unset: python3/python -c "print(40+2)" -> 42
#   C1  a /c/... script path works under MSYS_NO_PATHCONV=1
#   D1  second install is ok and the shim files are unchanged
#   D2  -AddToBashrc -BashrcPath twice -> marker block exactly once, second run bashrc=present
#   D3  no -AddToBashrc -> bashrc=skipped, bashrc file not created
#   E1  -PythonHome without python.exe -> exit non-zero, ok=false, reason python-not-found, no shim files
# Usage: py3-shim-install.tests.ps1
# Exit 0 = all GREEN. ASCII only on purpose.

$ErrorActionPreference = 'Stop'
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'script\synology-agent-script.ps1'
$gitBash = Join-Path $env:ProgramFiles 'Git\bin\bash.exe'

$script:failures = @()
function Assert-True([bool]$Cond, [string]$Note) { if (-not $Cond) { $script:failures += $Note } }

function Invoke-Wrapper([string[]]$WrapperArgs) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $out = & powershell -NoProfile -File $scriptPath @WrapperArgs 2>&1 } finally { $ErrorActionPreference = $prev }
    $code = $LASTEXITCODE
    $text = (@($out | ForEach-Object { "$_" }) -join "`n")
    $obj = $null
    try { $obj = $text | ConvertFrom-Json } catch { $obj = $null }
    return [pscustomobject]@{ Code = $code; Text = $text; Json = $obj }
}

function ConvertTo-Posix([string]$WinPath) {
    $p = $WinPath -replace '\\', '/'
    if ($p -match '^([A-Za-z]):(.*)$') { $p = '/' + $Matches[1].ToLower() + $Matches[2] }
    return $p
}

function Invoke-GitBash([string]$ShimDir, [string]$Cmd, [bool]$NoPathConv) {
    $posix = ConvertTo-Posix $ShimDir
    $prevErr = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $prevHome = $env:PYTHONHOME; $prevConv = $env:MSYS_NO_PATHCONV
    try {
        Remove-Item Env:\PYTHONHOME -ErrorAction SilentlyContinue
        if ($NoPathConv) { $env:MSYS_NO_PATHCONV = '1' } else { Remove-Item Env:\MSYS_NO_PATHCONV -ErrorAction SilentlyContinue }
        $out = & $gitBash -c ("PATH='" + $posix + "':" + '$PATH; ' + $Cmd) 2>&1
    } finally {
        $ErrorActionPreference = $prevErr
        if ($null -ne $prevHome) { $env:PYTHONHOME = $prevHome }
        if ($null -ne $prevConv) { $env:MSYS_NO_PATHCONV = $prevConv } else { Remove-Item Env:\MSYS_NO_PATHCONV -ErrorAction SilentlyContinue }
    }
    return (@($out | ForEach-Object { "$_" }) -join "`n").Trim()
}

$tmp = Join-Path ([IO.Path]::GetTempPath()) ('py3shim-' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $tmp | Out-Null
$shim = Join-Path $tmp 'shim'

try {
    # A1
    $d = Invoke-Wrapper @('-Action', 'describe')
    Assert-True ($null -ne $d.Json) 'A1: describe did not print JSON'
    if ($null -ne $d.Json) {
        Assert-True ($d.Json.version -eq 'v1.14.0') "A1: describe version is '$($d.Json.version)', expected v1.14.0"
        Assert-True (@($d.Json.actions) -contains 'py3-shim-install') 'A1: describe actions lacks py3-shim-install'
    }

    # B1
    $r = Invoke-Wrapper @('-Action', 'py3-shim-install', '-ShimDir', $shim)
    Assert-True ($r.Code -eq 0) "B1: install exit code $($r.Code): $($r.Text)"
    Assert-True ($null -ne $r.Json -and $r.Json.ok -eq $true) "B1: ok is not true: $($r.Text)"
    if ($null -ne $r.Json) {
        Assert-True (-not [string]::IsNullOrEmpty([string]$r.Json.shim_dir)) 'B1: JSON lacks shim_dir'
        Assert-True (-not [string]::IsNullOrEmpty([string]$r.Json.python_home)) 'B1: JSON lacks python_home'
    }
    Assert-True (Test-Path -LiteralPath (Join-Path $shim 'python3')) 'B1: python3 shim missing'
    Assert-True (Test-Path -LiteralPath (Join-Path $shim 'python')) 'B1: python shim missing'

    if ((Test-Path -LiteralPath (Join-Path $shim 'python3')) -and (Test-Path -LiteralPath $gitBash)) {
        # B2
        $o3 = Invoke-GitBash $shim 'python3 -c ''print(40+2)''' $false
        Assert-True ($o3 -eq '42') "B2: python3 printed '$o3'"
        $o2 = Invoke-GitBash $shim 'python -c ''print(40+2)''' $false
        Assert-True ($o2 -eq '42') "B2: python printed '$o2'"

        # C1
        $pyFile = Join-Path $tmp 'hello.py'
        [IO.File]::WriteAllText($pyFile, "print('shim-ok')`n", (New-Object Text.UTF8Encoding($false)))
        $posixPy = ConvertTo-Posix $pyFile
        $oc = Invoke-GitBash $shim ('python3 ' + $posixPy) $true
        Assert-True ($oc -eq 'shim-ok') "C1: /c/ path under MSYS_NO_PATHCONV=1 printed '$oc'"
    } else {
        Assert-True $false 'B2/C1: shim files or Git Bash missing, cannot run'
    }

    # D1
    $hash1 = @('python3', 'python' | ForEach-Object { if (Test-Path -LiteralPath (Join-Path $shim $_)) { (Get-FileHash -LiteralPath (Join-Path $shim $_)).Hash } else { 'none' } }) -join ','
    $r2 = Invoke-Wrapper @('-Action', 'py3-shim-install', '-ShimDir', $shim)
    Assert-True ($r2.Code -eq 0 -and $null -ne $r2.Json -and $r2.Json.ok -eq $true) "D1: second install not ok: $($r2.Text)"
    $hash2 = @('python3', 'python' | ForEach-Object { if (Test-Path -LiteralPath (Join-Path $shim $_)) { (Get-FileHash -LiteralPath (Join-Path $shim $_)).Hash } else { 'none' } }) -join ','
    Assert-True ($hash1 -eq $hash2) 'D1: shim file content changed on the second install'

    # D2
    $rc = Join-Path $tmp 'bashrc-test'
    $a1 = Invoke-Wrapper @('-Action', 'py3-shim-install', '-ShimDir', $shim, '-AddToBashrc', '-BashrcPath', $rc)
    Assert-True ($a1.Code -eq 0 -and $null -ne $a1.Json -and $a1.Json.bashrc -eq 'added') "D2: first -AddToBashrc bashrc is not 'added': $($a1.Text)"
    $a2 = Invoke-Wrapper @('-Action', 'py3-shim-install', '-ShimDir', $shim, '-AddToBashrc', '-BashrcPath', $rc)
    Assert-True ($a2.Code -eq 0 -and $null -ne $a2.Json -and $a2.Json.bashrc -eq 'present') "D2: second -AddToBashrc bashrc is not 'present': $($a2.Text)"
    if (Test-Path -LiteralPath $rc) {
        $rcText = [IO.File]::ReadAllText($rc)
        $count = ([regex]::Matches($rcText, 'py3-shim-install begin')).Count
        Assert-True ($count -eq 1) "D2: marker block appears $count times, expected 1"
    } else {
        Assert-True $false 'D2: bashrc test file was not created'
    }

    # D3
    $rc3 = Join-Path $tmp 'bashrc-none'
    $n = Invoke-Wrapper @('-Action', 'py3-shim-install', '-ShimDir', $shim, '-BashrcPath', $rc3)
    Assert-True ($n.Code -eq 0 -and $null -ne $n.Json -and $n.Json.bashrc -eq 'skipped') "D3: without -AddToBashrc bashrc is not 'skipped': $($n.Text)"
    Assert-True (-not (Test-Path -LiteralPath $rc3)) 'D3: bashrc file was created without -AddToBashrc'

    # E1
    $emptyHome = Join-Path $tmp 'nopython'
    New-Item -ItemType Directory -Path $emptyHome | Out-Null
    $shimBad = Join-Path $tmp 'shim-bad'
    $e = Invoke-Wrapper @('-Action', 'py3-shim-install', '-ShimDir', $shimBad, '-PythonHome', $emptyHome)
    Assert-True ($e.Code -ne 0) 'E1: exit code is 0 for a bad -PythonHome'
    Assert-True ($null -ne $e.Json -and $e.Json.ok -eq $false) "E1: ok is not false: $($e.Text)"
    Assert-True ($null -ne $e.Json -and $e.Json.reason -eq 'python-not-found') "E1: reason is not python-not-found: $($e.Text)"
    Assert-True (-not (Test-Path -LiteralPath (Join-Path $shimBad 'python3'))) 'E1: shim files were written for a bad -PythonHome'
}
finally {
    Remove-Item -LiteralPath $tmp -Recurse -ErrorAction SilentlyContinue
}

if ($script:failures.Count -gt 0) {
    foreach ($f in $script:failures) { Write-Output "FAIL: $f" }
    exit 1
}
Write-Output 'OK py3-shim-install scenarios GREEN'
exit 0
