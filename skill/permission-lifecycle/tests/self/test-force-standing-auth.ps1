# v1.22.0: rule (b) standing authorization -- a single synology-git-backend.ps1 call whose
# -RemoteRoot is /home/jenkins/agent-workspace or /home/jenkins/agent-space-rumi may carry
# -Force without an in-chat authorization keyword; every other -Force stays denied.
. "$PSScriptRoot\_common.ps1"
$hook = Join-Path $script:SkillDir 'hooks\hook-pretooluse-block.ps1'
$tmp = New-TempDir
$oldData = $env:PL_DATA_DIR
$env:PL_DATA_DIR = $tmp
$tr = Join-Path $tmp 'transcript.jsonl'
$human = [ordered]@{ type = 'user'; origin = @{ kind = 'human' }; message = @{ role = 'user'; content = 'please publish this change now' } }
Write-Fixture -Path $tr -Text (($human | ConvertTo-Json -Compress -Depth 5) + "`n")
$F = '-' + 'Force'
$be = 'powershell -NoProfile -ExecutionPolicy Bypass -File "C:/x/skills/synology-git-backend/synology-git-backend.ps1"'

function Invoke-Hook([string]$Cmd) {
    $p = [ordered]@{ tool_name = 'Bash'; tool_input = @{ command = $Cmd }; transcript_path = $tr } | ConvertTo-Json -Compress -Depth 5
    $out = $p | powershell -NoProfile -ExecutionPolicy Bypass -File $hook
    return (($out | Out-String) -match '"permissionDecision":"deny"')
}

$allow = @(
    "$be -Action sync-upload-ahead -RemoteRoot /home/jenkins/agent-space-rumi -FileMapFile `"C:/p/m.json`" -Message `"v1`" $F 2>&1 | tail -8",
    "$be -Action write-commit -RemoteRoot /home/jenkins/agent-workspace -RemotePath 00-SNQ-wiki/inbox/a.md -LocalFile C:/p/a.md -Message m $F",
    "$be -Action sync-upload-ahead -RemoteRoot `"/home/jenkins/agent-space-rumi`" $F -Message m"
)
$deny = @(
    "$be -Action sync-upload-ahead -RemoteRoot /home/jenkins/agent-framework -Message m $F",
    "$be -Action sync-upload-ahead -RemoteRoot /home/jenkins/agent-knowledge -Message m $F",
    "$be -Action sync-upload-ahead -RemoteRoot /home/jenkins/agent-space-rumi-other -Message m $F",
    "powershell -NoProfile -Command `"Copy-Item a b $F`"",
    "$be -Action sync-upload-ahead -RemoteRoot /home/jenkins/agent-space-rumi -Message m; powershell -Command `"Remove-Item x $F`"",
    "$be -Action sync-upload-ahead -RemoteRoot /home/jenkins/agent-space-rumi -Message m | powershell -Command `"Remove-Item x $F`"",
    "$be -Action sync-upload-ahead -RemoteRoot /home/jenkins/agent-space-rumi -Message m && Remove-Item x $F",
    "powershell -Command `"Remove-Item x $F`"; $be -Action sync-upload-ahead -RemoteRoot /home/jenkins/agent-space-rumi -Message m",
    "$be -Action sync-upload-ahead -RemoteRoot /home/jenkins/agent-space-rumi -Message m $F; Remove-Item y $F",
    "$be -RemoteRoot /home/jenkins/agent-framework -Message `"x -RemoteRoot /home/jenkins/agent-space-rumi`" $F"
)
$i = 0
foreach ($c in $allow) { $i++; Assert-True (-not (Invoke-Hook $c)) "standing auth passes allowed case $i" }
$i = 0
foreach ($c in $deny) { $i++; Assert-True (Invoke-Hook $c) "-Force still denied without keyword, case $i" }

$wl = Join-Path $tmp 'whitelist-log.jsonl'
$wlText = if (Test-Path $wl) { Get-Content $wl -Raw } else { '' }
Assert-True ($wlText -match 'synology-git-backend-standing-auth') 'standing-auth passes are logged to whitelist-log'
$hits = @([regex]::Matches($wlText, 'synology-git-backend-standing-auth')).Count
Assert-True ($hits -eq $allow.Count) "one whitelist-log entry per allowed case ($hits)"

$s = Get-Content (Join-Path $script:SkillDir 'SKILL.md') -Raw
Assert-True ($s -match 'synology-git-backend-standing-auth') 'SKILL.md documents the standing-auth exemption'

$env:PL_DATA_DIR = $oldData
Remove-Item -Recurse $tmp -ErrorAction SilentlyContinue
Exit-Result
