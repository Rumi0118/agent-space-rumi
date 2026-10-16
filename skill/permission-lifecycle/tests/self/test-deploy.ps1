# deploy: user-level settings.json points hooks (incl. PreToolUse, registered by space-install) at skills\permission-lifecycle\hooks.
. "$PSScriptRoot\_common.ps1"
$st = Join-Path $env:USERPROFILE '.claude\settings.json'
if (-not (Test-Path $st)) { Write-Output "  SKIP: no user settings.json"; exit 0 }
$raw = Get-Content $st -Raw
$bs = [string][char]92
$esc = $bs + $bs
$sk = 'skills' + $esc + 'permission-lifecycle' + $esc + 'hooks' + $esc
Assert-True ($raw.Contains($sk + 'hook-session-start.ps1')) 'SessionStart hook uses skills hooks path'
Assert-True ($raw.Contains($sk + 'hook-userpromptsubmit-analysis-check.ps1')) 'UserPromptSubmit hook uses skills hooks path'
Assert-True ($raw -notmatch 'hooks[\/]+permission-lifecycle[\/]+hook-') 'no hook command points into the data dir'
Assert-True ($raw.Contains($sk + 'hook-pretooluse-block.ps1')) 'PreToolUse hook registered via skills hooks path (space-install hooks-to-ensure)'
$dd = Join-Path $env:USERPROFILE '.claude\hooks\permission-lifecycle'
if (Test-Path $dd) {
    $code = @(Get-ChildItem $dd -File -Filter '*.ps1')
    Assert-True ($code.Count -eq 0) "no code files in data dir (found $($code.Count))"
}
Exit-Result
