# run-offline.ps1 -- run only the OFFLINE tests of synology-git-backend (no NAS, no network, no key).
# Picks every tests\*.tests.ps1 and tests\spec-gate\*.tests.ps1 whose header carries `# Mode: Offline`; a `# Mode: Live` test is
# listed as SKIP-LIVE and never started; a test with no Mode marker is RED (an unmarked test cannot be told apart).
# Each test runs in its own powershell child. A test is RED when its exit code is not 0 or it passes the -TimeoutSec limit.
# Usage: run-offline.ps1 [-TimeoutSec 300] [-Only <name-substring>]
# Output: GREEN/RED/SKIP-LIVE line per test, then  OFFLINE-TESTS: run=<N> green=<G> red=<R> skipped-live=<L>
#         and the last line  OFFLINE-TESTS-EXIT: <n>.  Exit 0 only when run > 0 and every offline test is GREEN.
# ASCII only.
param([int]$TimeoutSec = 300, [string]$Only = '')
$ErrorActionPreference = 'Stop'
$files = @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.tests.ps1' -File) + @(
    $(if (Test-Path -LiteralPath (Join-Path $PSScriptRoot 'spec-gate')) { Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'spec-gate') -Filter '*.tests.ps1' -File })
)
if ($Only) { $files = @($files | Where-Object { $_.Name -like "*$Only*" }) }
$run = 0; $green = 0; $red = 0; $live = 0
foreach ($f in ($files | Sort-Object FullName)) {
    $text = [IO.File]::ReadAllText($f.FullName, [Text.Encoding]::UTF8)
    $m = [regex]::Match($text, '(?m)^#\s*Mode:\s*(Offline|Live)\b')
    if (-not $m.Success) { $run++; $red++; Write-Output "RED $($f.Name): no '# Mode: Offline|Live' marker"; continue }
    if ($m.Groups[1].Value -eq 'Live') { $live++; Write-Output "SKIP-LIVE $($f.Name)"; continue }
    $run++
    $out = Join-Path ([IO.Path]::GetTempPath()) ("sgb-run-offline-" + [guid]::NewGuid().ToString('N').Substring(0, 8) + '.out')
    $p = Start-Process -FilePath 'powershell' -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$($f.FullName)`"") -NoNewWindow -PassThru -RedirectStandardOutput $out -RedirectStandardError "$out.err"
    $null = $p.Handle   # cache the process handle so ExitCode is readable after exit
    if (-not $p.WaitForExit($TimeoutSec * 1000)) { try { $p.Kill() } catch { }; $red++; Write-Output "RED $($f.Name): timeout after ${TimeoutSec}s"; continue }
    $p.WaitForExit()
    $code = $p.ExitCode
    if ($code -eq 0) { $green++; Write-Output "GREEN $($f.Name)" }
    else {
        $red++
        $tail = @(Get-Content -LiteralPath $out -ErrorAction SilentlyContinue | Where-Object { $_ -match 'FAIL' } | Select-Object -First 3) -join ' | '
        Write-Output "RED $($f.Name): exit $code $tail"
    }
    Remove-Item -LiteralPath $out, "$out.err" -ErrorAction SilentlyContinue
}
if ($run -eq 0) { Write-Output 'RED: no offline test found' }
Write-Output "OFFLINE-TESTS: run=$run green=$green red=$red skipped-live=$live"
$exit = if ($run -gt 0 -and $red -eq 0) { 0 } else { 1 }
Write-Output "OFFLINE-TESTS-EXIT: $exit"
exit $exit
