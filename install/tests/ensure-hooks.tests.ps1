# Self-test for install/script/ensure-hooks.ps1 (hermetic: temp HomeRoot, temp settings).
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$script = Join-Path $here '..\script\ensure-hooks.ps1'
$manifest = Join-Path $here '..\manifest\hooks-to-ensure.json'
$fail = 0
function Check([bool]$ok, [string]$msg) { if ($ok) { Write-Output "  PASS: $msg" } else { Write-Output "  FAIL: $msg"; $script:fail++ } }
function Run([string[]]$extra) { $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $script -ManifestPath $manifest -HomeRoot $home_ @extra 2>&1; return @{ out = ($o -join "`n"); rc = $LASTEXITCODE } }

$home_ = Join-Path ([IO.Path]::GetTempPath()) ("eh-test-" + [guid]::NewGuid().ToString('N'))
foreach ($h in @((Get-Content -LiteralPath $manifest -Raw | ConvertFrom-Json).hooks)) {
    $f = Join-Path $home_ ([string]$h.script_subpath)
    New-Item -ItemType Directory -Path (Split-Path -Parent $f) -Force | Out-Null
    Set-Content -LiteralPath $f -Value 'x'
}
$hd = Join-Path $home_ 'skills\permission-lifecycle\hooks'
$sp = Join-Path $home_ 'settings.json'
$other = '{"permissions":{"allow":["Bash(x)"]},"hooks":{"PreToolUse":[{"matcher":"Foo","hooks":[{"type":"command","command":"other.exe"}]}]}}'
[IO.File]::WriteAllText($sp, $other, [Text.UTF8Encoding]::new($false))

$r = Run @('-Check')
Check ($r.rc -eq 1 -and $r.out -match 'pretooluse-block: UNREGISTERED') '-Check reports UNREGISTERED and exits 1'
Check ([IO.File]::ReadAllText($sp) -eq $other) '-Check does not modify settings.json'

$r = Run @()
Check ($r.rc -eq 0) 'apply exits 0'
$s = Get-Content -LiteralPath $sp -Raw | ConvertFrom-Json
Check ($s.permissions.allow -contains 'Bash(x)') 'unrelated settings preserved'
Check (@($s.hooks.PreToolUse).Count -eq 2 -and @($s.hooks.PreToolUse)[0].hooks[0].command -eq 'other.exe') 'existing PreToolUse hook preserved, one entry added'
Check (@($s.hooks.SessionStart).Count -eq 1 -and @($s.hooks.UserPromptSubmit).Count -eq 1) 'SessionStart/UserPromptSubmit added'
Check ((@($s.hooks.PreToolUse)[1].hooks[0].command) -like '*hook-pretooluse-block.ps1"') 'command points at the PreToolUse script with quoted path'
Check ((Get-ChildItem $home_ -Filter 'settings.json.bak-ensure-hooks-*').Count -eq 1) 'backup written'

$r = Run @()
$s2 = Get-Content -LiteralPath $sp -Raw | ConvertFrom-Json
Check ($r.rc -eq 0 -and @($s2.hooks.PreToolUse).Count -eq 2 -and @($s2.hooks.SessionStart).Count -eq 1) 'second run is a no-op (idempotent)'
$r = Run @('-Check')
Check ($r.rc -eq 0) '-Check exits 0 once all registered'

# Legacy registrations (flat and v1.10 hooks\ subfolder layout) next to the current one.
$s3 = Get-Content -LiteralPath $sp -Raw | ConvertFrom-Json
$cmdFlat = 'powershell -File "C:/Users/X/.claude/hooks/permission-lifecycle/hook-userpromptsubmit-analysis-check.ps1"'
$cmdSub = 'powershell -File "C:\Users\X\.claude\hooks\permission-lifecycle\hooks\hook-userpromptsubmit-analysis-check.ps1"'
$s3.hooks.UserPromptSubmit = @(@($s3.hooks.UserPromptSubmit) + @([pscustomobject]@{ hooks = @([pscustomobject]@{ type = 'command'; command = $cmdFlat }, [pscustomobject]@{ type = 'command'; command = $cmdSub }) }))
[IO.File]::WriteAllText($sp, ($s3 | ConvertTo-Json -Depth 8), [Text.UTF8Encoding]::new($false))
# Stale code copies: top level and v1.10 hooks\ / script\ subfolders; data files stay.
$dd = Join-Path $home_ 'hooks\permission-lifecycle'
foreach ($p in 'old.ps1', 'hooks\hook-a.ps1', 'hooks\hook-a.ps1.basehash', 'script\lib.ps1', 'script\lib.ps1.basehash', 'pending-audit.json') {
    $f = Join-Path $dd $p
    New-Item -ItemType Directory -Path (Split-Path -Parent $f) -Force | Out-Null
    Set-Content -LiteralPath $f -Value 'x'
}
$r = Run @('-Check')
Check ($r.rc -eq 1 -and ([regex]::Matches($r.out, 'STALE_REGISTRATION')).Count -eq 2) '-Check reports both legacy layouts as STALE_REGISTRATION'
Check ($r.out -match 'STALE_CODE_COPIES \(5 file') '-Check counts stale copies in the data dir and its hooks\ / script\ subfolders'
Check (Test-Path -LiteralPath (Join-Path $dd 'hooks\hook-a.ps1')) '-Check moves nothing'
$r = Run @()
$s4 = Get-Content -LiteralPath $sp -Raw | ConvertFrom-Json
$cmds = @($s4.hooks.UserPromptSubmit | ForEach-Object { @($_.hooks) } | ForEach-Object { [string]$_.command })
Check ($r.rc -eq 0 -and $cmds.Count -eq 1 -and $cmds[0] -like '*skills\permission-lifecycle\hooks\hook-userpromptsubmit-analysis-check.ps1"') 'apply removes both legacy registrations and keeps the current one'
$arch = @(Get-ChildItem -LiteralPath (Join-Path $dd 'archive') -Directory -Filter 'stale-code-*')
Check ($arch.Count -eq 1 -and (Test-Path -LiteralPath (Join-Path $arch[0].FullName 'hooks\hook-a.ps1.basehash')) -and (Test-Path -LiteralPath (Join-Path $arch[0].FullName 'script\lib.ps1')) -and (Test-Path -LiteralPath (Join-Path $arch[0].FullName 'old.ps1'))) 'apply moves stale copies to archive\stale-code-*, keeping subfolders'
Check (-not (Test-Path -LiteralPath (Join-Path $dd 'hooks\hook-a.ps1')) -and (Test-Path -LiteralPath (Join-Path $dd 'pending-audit.json'))) 'stale copies gone from the data dir, data files stay'
$r = Run @('-Check')
Check ($r.rc -eq 0) '-Check exits 0 after cleanup'

$alt = '{"hooks":{"PreToolUse":[{"matcher":"","hooks":[{"type":"command","command":"powershell -File \"C:/USERS/Other/.claude/skills/permission-lifecycle/hooks/hook-pretooluse-block.ps1\""}]}]}}'
[IO.File]::WriteAllText($sp, $alt, [Text.UTF8Encoding]::new($false))
$r = Run @('-Check')
Check ($r.out -match 'pretooluse-block: REGISTERED') 'entry with forward slashes / other case / other user dir counts as registered'
Remove-Item -LiteralPath (Join-Path $hd 'hook-pretooluse-block.ps1')
$r = Run @('-Check')
Check ($r.rc -eq 1 -and $r.out -match 'SCRIPT_MISSING') 'missing script reported as SCRIPT_MISSING'

Remove-Item -LiteralPath $home_ -Recurse -Force
if ($fail) { Write-Output "FAILED: $fail"; exit 1 }
Write-Output 'ALL PASS'; exit 0
