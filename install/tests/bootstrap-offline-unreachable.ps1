# Self-test for install/script/bootstrap-install.ps1 sync-status branching (hermetic: temp clone, temp HomeRoot, stub sync-status).
# UNREACHABLE with a clone present continues and prints the not-synced marker; DIVERGED and DIRTY still refuse (exit 1).
param([string]$BootstrapScript = (Join-Path $PSScriptRoot '..\script\bootstrap-install.ps1'))
$ErrorActionPreference = 'Stop'
$marker = -join ([char[]](0x672A, 0x8207, 0x4E0A, 0x6E38, 0x540C, 0x6B65))
$fail = 0
function Check([bool]$ok, [string]$msg) { if ($ok) { Write-Output "  PASS: $msg" } else { Write-Output "  FAIL: $msg"; $script:fail++ } }

$root = Join-Path $env:TEMP ('bo-test-' + [guid]::NewGuid().ToString('N'))
$clone = Join-Path $root 'clone'
$manifestDir = Join-Path $clone 'install\manifest'
New-Item -ItemType Directory -Path $manifestDir -Force | Out-Null
[IO.File]::WriteAllText((Join-Path $manifestDir 'install-items.json'), '{"items":[]}', [Text.UTF8Encoding]::new($false))
[IO.File]::WriteAllText((Join-Path $manifestDir 'hooks-to-ensure.json'), '{"hooks":[]}', [Text.UTF8Encoding]::new($false))
$homeRoot = Join-Path $root 'home'
New-Item -ItemType Directory -Path $homeRoot -Force | Out-Null

function Invoke-Bootstrap([string]$State) {
    $stub = Join-Path $root ("stub-$State.ps1")
    [IO.File]::WriteAllText($stub, "param([string]`$ClonePath,[string]`$RemoteUrl,[string]`$Branch,[string[]]`$IgnorePatterns)`r`nWrite-Output '$State'", [Text.UTF8Encoding]::new($false))
    $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $BootstrapScript -ClonePath $clone -HomeRoot $homeRoot -SyncStatusScript $stub -RestorePublishedScript (Join-Path $root 'absent.ps1') 2>&1
    return @{ out = ($o | ForEach-Object { "$_" }) -join "`n"; rc = $LASTEXITCODE }
}

$r = Invoke-Bootstrap 'UNREACHABLE'
Check ($r.rc -eq 0) "UNREACHABLE continues and exits 0 (rc=$($r.rc))"
Check ($r.out.Contains($marker)) 'UNREACHABLE output carries the not-synced marker'
Check ($r.out -notmatch 'RESULT: REFUSED') 'UNREACHABLE is not refused'

$r = Invoke-Bootstrap 'DIVERGED'
Check ($r.rc -eq 1 -and $r.out -match 'RESULT: REFUSED') 'DIVERGED still refuses with exit 1'
$r = Invoke-Bootstrap 'DIRTY'
Check ($r.rc -eq 1 -and $r.out -match 'RESULT: REFUSED') 'DIRTY still refuses with exit 1'

if (Test-Path -LiteralPath $root) { Remove-Item -LiteralPath $root -Recurse -Force }
if ($fail -gt 0) { Write-Output "FAIL: $fail check(s)"; exit 1 }
Write-Output 'PASS'
exit 0
