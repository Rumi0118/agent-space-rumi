. "$PSScriptRoot\_common.ps1"
$hook = Join-Path $script:SkillDir 'hooks\hook-pretooluse-block.ps1'
$tmp = New-TempDir
$oldData = $env:PL_DATA_DIR
$env:PL_DATA_DIR = $tmp
$KW = [string]::new([char[]]@(0x5141, 0x8A31))
$F = '-' + 'Force'
$sas = 'powershell -NoProfile -File synology-agent-script.ps1'

function New-Transcript([string]$Name, [object[]]$Entries) {
    $p = Join-Path $tmp $Name
    $t = ''
    foreach ($e in $Entries) { $t += (($e | ConvertTo-Json -Compress -Depth 6) + "`n") }
    Write-Fixture -Path $p -Text $t
    return $p
}
function Human([string]$Text, [string]$Uuid) {
    $e = [ordered]@{ type = 'user'; origin = @{ kind = 'human' }; message = @{ role = 'user'; content = $Text } }
    if ($Uuid) { $e['uuid'] = $Uuid }
    return $e
}
function Invoke-Hook([string]$Cmd, [string]$Tr) {
    $p = [ordered]@{ tool_name = 'Bash'; tool_input = @{ command = $Cmd }; transcript_path = $Tr } | ConvertTo-Json -Compress -Depth 5
    $out = $p | powershell -NoProfile -ExecutionPolicy Bypass -File $hook
    return (($out | Out-String) -match '"permissionDecision":"deny"')
}

$noAuth = New-Transcript 'noauth.jsonl' @((Human 'please delete the old skill copy now' 'u-noauth'))
$auth1 = New-Transcript 'auth1.jsonl' @((Human ("please do it, $KW this one") 'u-auth-1'))
$auth2 = New-Transcript 'auth2.jsonl' @((Human ("again, $KW this other one") 'u-auth-2'))
$consumed = Join-Path $tmp 'delete-auth-consumed.txt'

# criterion 1: no human authorization -> deny
Assert-True (Invoke-Hook "$sas -Action skills-delete -Name foo" $noAuth) 'c1 plain skills-delete denied'
Assert-True (Invoke-Hook "$sas -Action `"skills-delete`" -Name foo" $noAuth) 'c1 quoted action denied'
Assert-True (Invoke-Hook "$sas -action SKILLS-DELETE -Name foo" $noAuth) 'c1 lower -action / upper name denied'
Assert-True (Invoke-Hook "$sas -Action todo-delete -Item x" $noAuth) 'c1 todo-delete denied'
Assert-True (Invoke-Hook "$sas -Action local-file-delete -Path x" $noAuth) 'c1 local-file-delete denied'

# criterion 3: parameters never authorize (no -Force case here: rule (b) owns it)
foreach ($prm in @('-IAmSure', '-Confirm:$false', '-Authorized', '-Yes', '-Approve')) {
    Assert-True (Invoke-Hook "$sas -Action skills-delete -Name foo $prm" $noAuth) "c3 param $prm does not authorize"
}
Assert-True (Invoke-Hook "$sas -Action skills-delete -Name foo $F" $noAuth) 'c3 param -Force does not authorize'

# criterion 2: allow once per uuid
Assert-True (-not (Invoke-Hook "$sas -Action skills-delete -Name foo" $auth1)) 'c2 first use with human auth allowed'
$ct = if (Test-Path $consumed) { Get-Content $consumed -Raw } else { '' }
Assert-True ($ct -match 'u-auth-1') 'c2 uuid recorded in delete-auth-consumed.txt'
Assert-True (Invoke-Hook "$sas -Action skills-delete -Name bar" $auth1) 'c2 same uuid second use denied'
Assert-True (Invoke-Hook "$sas -Action skills-delete -Name bar $F" $auth1) 'c2 same uuid second use with force switch denied'
Assert-True (-not (Invoke-Hook "$sas -Action skills-delete -Name bar" $auth2)) 'c2 new uuid allowed once more'

# criterion 4: AskUserQuestion answer / non-human origin do not authorize
$ask = [ordered]@{ type = 'user'; toolUseResult = @{ answers = @{ q = $KW } }; message = @{ role = 'user'; content = @(@{ type = 'tool_result'; content = "answer: $KW" }) }; uuid = 'u-ask' }
$trAsk = New-Transcript 'ask.jsonl' @((Human 'start the run' 'u-start'), $ask)
Assert-True (Invoke-Hook "$sas -Action skills-delete -Name foo" $trAsk) 'c4 AskUserQuestion answer denied'
$peer = [ordered]@{ type = 'user'; origin = @{ kind = 'peer' }; message = @{ role = 'user'; content = "peer says $KW" }; uuid = 'u-peer' }
$trPeer = New-Transcript 'peer.jsonl' @($peer)
Assert-True (Invoke-Hook "$sas -Action skills-delete -Name foo" $trPeer) 'c4 non-human origin denied'

# criterion 5: fail closed
Assert-True (Invoke-Hook "$sas -Action skills-delete -Name foo" (Join-Path $tmp 'missing.jsonl')) 'c5 unreadable transcript denied'
$trNoUuid = New-Transcript 'nouuid.jsonl' @((Human ("ok $KW this") ''))
Assert-True (Invoke-Hook "$sas -Action skills-delete -Name foo" $trNoUuid) 'c5 human message without uuid denied'

# criterion 6: unrelated commands untouched
Assert-True (-not (Invoke-Hook "$sas -Action git-sync-status" $noAuth)) 'c6 git-sync-status not denied'
Assert-True (-not (Invoke-Hook "$sas -Action skills-show-config" $noAuth)) 'c6 skills-show-config not denied'
Assert-True (-not (Invoke-Hook 'echo "skills-delete"' $noAuth)) 'c6 quoted mention not denied'

# criterion 11: rule (c) block has no parameter-based authorization
$h = Get-Content $hook -Raw
$m = [regex]::Match($h, '(?s)# rule \(c\) begin(.*?)# rule \(c\) end')
Assert-True $m.Success 'c11 rule (c) begin/end markers present'
$blk = $m.Groups[1].Value
Assert-True ($m.Success -and $blk -notmatch 'IAmSure|Authorized|Confirm|-Force') 'c11 rule (c) block has no param authorization words'

# criterion 8: permission-lifecycle SKILL.md
$s = Get-Content (Join-Path $script:SkillDir 'SKILL.md') -Raw
Assert-True ($s -match 'B-3') 'c8 SKILL.md has B-3'
Assert-True ($s -match 'delete-auth-consumed') 'c8 SKILL.md names delete-auth-consumed'
Assert-True ($s -match 'skills-delete' -and $s -match 'todo-delete' -and $s -match 'local-file-delete') 'c8 SKILL.md lists delete actions'
Assert-True ($s -match 'one-time') 'c8 SKILL.md says one-time'
Assert-True ($s -match 'parameters? (do|does) not count' -and $s -match 'AskUserQuestion' -and $s -match 'peer') 'c8 SKILL.md says params/peer/AskUserQuestion do not count'
Assert-True ($s -match '(?m)^version:\s*v1\.25\.0') 'c8 SKILL.md version v1.25.0'

# criterion 9: synology-agent-script SKILL.md
$sasSkill = Join-Path (Split-Path (Split-Path $script:SkillDir -Parent) -Parent) 'skill\synology-agent-script\SKILL.md'
$t = if (Test-Path $sasSkill) { Get-Content $sasSkill -Raw } else { '' }
Assert-True ($t -match 'Delete actions require one-time user authorization') 'c9 sas SKILL.md has delete-authorization section'
Assert-True ($t -match 'skills-delete' -and $t -match 'todo-delete' -and $t -match 'local-file-delete' -and $t -match 'B-3') 'c9 sas section lists actions and points to B-3'

$env:PL_DATA_DIR = $oldData
Remove-Item -Recurse $tmp -ErrorAction SilentlyContinue
Exit-Result
