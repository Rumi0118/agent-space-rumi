<#
.SYNOPSIS
  /sgb-spec-gate mechanical check: does synology-git-backend comply with Synology-git-backend-SPEC.md?

.DESCRIPTION
  Static, offline text analysis (no network, no remote shell calls, never writes into the inspected tree).
  Output, one line each:
    MISMATCH AC<n> <check-id> <detail>   a deviation; <n> is the AC number in the MAIN item
                                         todo-sgb-publish-contract-spec-20261020 (AC-NONE = no AC fits, reason given)
    SUBJECT <check-id> <subject>         follows its MISMATCH line, one per violating subject (stable content key, never a line number)
    INFO <check-id> <detail>             not decidable statically / informational (live tests, -Force mentions)
    OK <check-id> <detail>               check passed
    NEW <check-id> <subject>             (-BaselineFile only) subject present now, absent from the baseline
    STALE <check-id> <subject>           (-BaselineFile only) subject in the baseline, no longer present
  Exit: 0 = no MISMATCH (this is the answer to question sgb-1), 1 = at least one MISMATCH, 2 = usage error.
  With -BaselineFile (lines `<check-id> <subject>`, blank and `#` lines ignored; non-ASCII is written as \uXXXX):
    exit 3 = at least one NEW; 4 = no NEW, at least one STALE; 1 = MISMATCH remain, all baselined, none STALE;
    0 = no MISMATCH and no STALE; 2 = baseline file missing or unreadable (the baseline only shrinks).
  Subject key per check-id: C02-mutating-subset / C02-classified / C03-dryrun / C04-result-used / C09-skill-actions /
    C09-readme-actions / C09-describe-capabilities = action name; C02-required-action = action name; C04-result-fields = field name;
    C04-statuses = status value; C05-* and C09-dead-claude-skills and C14 = the violating code line, trimmed and whitespace-collapsed
    (a repeated text gets ` #2`, ` #3` ...); C13-test-markers and C13-hardcoded-path = test file name; C13-categories = category number;
    C15-skill-questions = sgb-<n>; C16-no-checklist = relative path; every other check-id = one fixed word (see the Out-Mismatch calls).
  Main-item SPEC-5 / SPEC-4 / SPEC-5b / SPEC-8 labels are read as SPEC section 8 categories 3 / 4 / 5 / 8.
  Test markers are `# Mode: Offline|Live` and `# SPEC-8.<n>` (n = SPEC section 8 category, 1..8).

.PARAMETER SpecPath    Path of Synology-git-backend-SPEC.md (must exist).
.PARAMETER BaseRef     Git ref of the starting point; used only with local `git show` for the version-bump rule. Empty = skip.
.PARAMETER DeployRoot  Deployed claude directory (holds commands\sgb-spec-gate.md). Default: $env:USERPROFILE\.claude
.PARAMETER SkillRoot   Skill directory under inspection. Default: two levels above this script.
.PARAMETER RepoRoot    Repository root (holds commands\ and install\manifest\). Default: two levels above SkillRoot.
.PARAMETER BaselineFile  Subject baseline to compare against (see Exit). Empty = no baseline mode, behaviour and exit codes as before.
#>
[CmdletBinding()]
param(
    [string]$SpecPath,
    [string]$BaseRef = '',
    [string]$DeployRoot = '',
    [string]$SkillRoot = '',
    [string]$RepoRoot = '',
    [string]$BaselineFile = ''
)
$ErrorActionPreference = 'Stop'

function Stop-Usage([string]$m) {
    Write-Output "USAGE: $m"
    Write-Output 'check-sgb-spec.ps1 -SpecPath <SPEC.md> [-BaseRef <git ref>] [-DeployRoot <dir>] [-SkillRoot <dir>] [-RepoRoot <dir>] [-BaselineFile <subjects.txt>]'
    exit 2
}
if (-not $SkillRoot) { $SkillRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..')) }
if (-not $RepoRoot) { $RepoRoot = [IO.Path]::GetFullPath((Join-Path $SkillRoot '..\..')) }
if (-not $DeployRoot) { $DeployRoot = Join-Path $env:USERPROFILE '.claude' }
if (-not $SpecPath -or -not (Test-Path -LiteralPath $SpecPath -PathType Leaf)) { Stop-Usage "SPEC file not found: '$SpecPath'" }
$bePath = Join-Path $SkillRoot 'synology-git-backend.ps1'
if (-not (Test-Path -LiteralPath $bePath)) { Stop-Usage "backend not found under SkillRoot: $bePath" }
$baselineKeys = $null
if ($BaselineFile) {
    if (-not (Test-Path -LiteralPath $BaselineFile -PathType Leaf)) { Stop-Usage "baseline file not found: '$BaselineFile'" }
    try { $baseLines = [IO.File]::ReadAllLines($BaselineFile) } catch { Stop-Usage "baseline file unreadable: '$BaselineFile'" }
    $baselineKeys = New-Object System.Collections.Generic.HashSet[string]
    foreach ($bl in $baseLines) {
        $bt = $bl.Trim()
        if ($bt -eq '' -or $bt.StartsWith('#')) { continue }
        [void]$baselineKeys.Add($bt)
    }
}

$script:mismatch = 0
$script:subjectKeys = New-Object System.Collections.Generic.List[string]
function ConvertTo-SubjectText([string]$s) {
    $t = ($s -replace '\s+', ' ').Trim()
    $sb = New-Object System.Text.StringBuilder
    foreach ($ch in $t.ToCharArray()) {
        if ([int]$ch -lt 32 -or [int]$ch -gt 126) { [void]$sb.AppendFormat('\u{0:X4}', [int]$ch) } else { [void]$sb.Append($ch) }
    }
    return $sb.ToString()
}
function Out-Mismatch([string]$ac, [string]$id, [string]$msg, [string[]]$subject = @('-')) {
    $script:mismatch++
    Write-Output "MISMATCH $ac $id $msg"
    foreach ($s in $subject) {
        $t = ConvertTo-SubjectText $s
        if ($t -eq '') { $t = '-' }
        $key = "$id $t"
        if (-not $script:subjectKeys.Contains($key)) { $script:subjectKeys.Add($key) }
        Write-Output "SUBJECT $key"
    }
}
function Out-Info([string]$id, [string]$msg) { Write-Output "INFO $id $msg" }
function Out-Ok([string]$id, [string]$msg) { Write-Output "OK $id $msg" }
function Read-Lines([string]$p) { return [IO.File]::ReadAllLines($p) }
function Read-Text([string]$p) { return [IO.File]::ReadAllText($p) }

$lines = Read-Lines $bePath
$text = Read-Text $bePath
# code view: drop whole-line comments but keep line numbers
$code = New-Object System.Collections.Generic.List[object]
for ($i = 0; $i -lt $lines.Count; $i++) {
    if (-not $lines[$i].TrimStart().StartsWith('#')) { $code.Add([pscustomobject]@{ N = $i + 1; T = $lines[$i] }) }
}
function Get-CodeMatches([string]$pattern) {
    return @($code | Where-Object { $_.T -match $pattern })
}
function Format-LineNums($hits) { return (($hits | ForEach-Object { $_.N }) -join ',') }
# subject keys for violating code lines: trimmed text (not the line number); a repeated text gets ' #2', ' #3' ...
function Get-LineSubjects($hits) {
    $cnt = @{}; $o = @()
    foreach ($h in $hits) {
        $k = ConvertTo-SubjectText $h.T
        $cnt[$k] = 1 + [int]$cnt[$k]
        if ($cnt[$k] -gt 1) { $k = "$k #$($cnt[$k])" }
        $o += $k
    }
    return $o
}

function Get-Block([string]$name) {
    $start = -1
    for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match "^\s{4}'$([regex]::Escape($name))'\s*\{") { $start = $i; break } }
    if ($start -lt 0) { return $null }
    $end = $lines.Count - 1
    for ($j = $start + 1; $j -lt $lines.Count; $j++) {
        if ($lines[$j] -match "^\s{4}'[a-z-]+'\s*\{" -or $lines[$j] -match '^\}') { $end = $j - 1; break }
    }
    $o = @()
    for ($k = $start; $k -le $end; $k++) { if (-not $lines[$k].TrimStart().StartsWith('#')) { $o += $lines[$k] } }
    return ($o -join "`n")
}
function Get-Function([string]$name) {
    $start = -1
    for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match "^function\s+$([regex]::Escape($name))\b") { $start = $i; break } }
    if ($start -lt 0) { return $null }
    $end = $lines.Count - 1
    for ($j = $start + 1; $j -lt $lines.Count; $j++) { if ($lines[$j] -match '^\}\s*$') { $end = $j; break } }
    $o = @()
    for ($k = $start; $k -le $end; $k++) { if (-not $lines[$k].TrimStart().StartsWith('#')) { $o += $lines[$k] } }
    return ($o -join "`n")
}

# ---- action inventory -------------------------------------------------------------
$actions = @()
for ($i = 0; $i -lt $lines.Count - 1; $i++) {
    if ($lines[$i] -match 'ValidateSet\(' -and $lines[$i + 1] -match '\$Action\b') {
        $actions = @([regex]::Matches($lines[$i], "'([a-z-]+)'") | ForEach-Object { $_.Groups[1].Value })
        break
    }
}
$mutating = @()
$mutLine = $code | Where-Object { $_.T -match '\$mutatingActions\s*=\s*@\(' } | Select-Object -First 1
if ($mutLine) { $mutating = @([regex]::Matches($mutLine.T, "'([a-z-]+)'") | ForEach-Object { $_.Groups[1].Value }) }
if ($actions.Count -eq 0) { Out-Mismatch 'AC1' 'C02-actions' 'no [ValidateSet(...)] on $Action found' @('ValidateSet') } else { Out-Info 'C02-actions' "$($actions.Count) actions in ValidateSet" }
$bad = @($mutating | Where-Object { $_ -notin $actions })
if ($bad.Count) { Out-Mismatch 'AC1' 'C02-mutating-subset' "mutatingActions not in ValidateSet: $($bad -join ',')" $bad } else { Out-Ok 'C02-mutating-subset' "$($mutating.Count) mutating actions all in ValidateSet" }
foreach ($need in @('rebase-continue')) {
    if ($need -notin $actions) { Out-Mismatch 'AC1' 'C02-required-action' "$need missing from ValidateSet" @($need) }
    elseif ($need -notin $mutating) { Out-Mismatch 'AC1' 'C02-required-action' "$need is not in `$mutatingActions (no lock / DryRun handling decision)" @($need) }
    else { Out-Ok 'C02-required-action' "$need present in ValidateSet and mutatingActions" }
}
# queue-hold / queue-release / record-note only touch the git queue sheet: no NAS lock, no git change, so no DryRun path.
# init-identity-config only writes the local identity config.json: no NAS, no lock, no git change, so no DryRun path.
# Every action must be classified: mutating (in $mutatingActions) or read-only (listed here). A new action in neither is a lock / DryRun decision nobody made.
$readOnlyActions = @('status', 'read', 'list', 'describe', 'rev-parse', 'diff-paths', 'find', 'grep', 'log', 'verify-published', 'nas-rev-sync', 'branch-heads', 'queue-hold', 'queue-release', 'record-note', 'stash-list', 'stash-show', 'init-identity-config')
$unclassified = @($actions | Where-Object { $_ -notin $mutating -and $_ -notin $readOnlyActions })
if ($actions.Count -gt 0) {
    if ($unclassified.Count) { Out-Mismatch 'AC1' 'C02-classified' "actions neither in `$mutatingActions nor in the read-only list (decide lock / DryRun handling, then classify): $($unclassified -join ',')" $unclassified }
    else { Out-Ok 'C02-classified' "all $($actions.Count) actions classified ($($mutating.Count) mutating, $($readOnlyActions.Count) read-only)" }
}

# ---- AC1: DryRun for every mutating action ----------------------------------------
$guard = $false
$mi = -1; $si = -1
for ($i = 0; $i -lt $code.Count; $i++) {
    if ($mi -lt 0 -and $code[$i].T -match '\$mutatingActions\s*=\s*@\(') { $mi = $i }
    if ($mi -ge 0 -and $code[$i].T -match 'switch\s*\(\s*\$Action\s*\)') { $si = $i; break }
}
if ($mi -ge 0 -and $si -gt $mi) { for ($i = $mi; $i -lt $si; $i++) { if ($code[$i].T -match '\$DryRun') { $guard = $true } } }
if ($guard) { Out-Ok 'C03-dryrun' 'global DryRun guard before the action switch' }
else {
    $noDry = @(); $noDryNames = @()
    foreach ($a in $mutating) {
        $blk = Get-Block $a
        if ($null -eq $blk) { $noDry += "$a(no case block)"; $noDryNames += $a; continue }
        if ($blk -notmatch '\$DryRun') { $noDry += $a; $noDryNames += $a }
    }
    if ($noDry.Count) { Out-Mismatch 'AC1' 'C03-dryrun' "mutating actions that never read `$DryRun (silently execute): $($noDry -join ',')" $noDryNames }
    else { Out-Ok 'C03-dryrun' 'every mutating action handles $DryRun' }
}

# ---- AC2: single result function, 12 fields, 5 statuses ---------------------------
$fields = @('status', 'code', 'repo', 'branch', 'action', 'requested_paths', 'commit', 'published', 'verified', 'side_effects', 'requires_user_authorization', 'safe_next_action')
$statuses = @('COMPLETED', 'ALREADY_SYNCED', 'BLOCKED', 'FAILED', 'PARTIAL')
$resultFn = $null; $bestMissing = $null
foreach ($m in [regex]::Matches($text, '(?m)^function\s+([\w-]+)')) {
    $body = Get-Function $m.Groups[1].Value
    $miss = @($fields | Where-Object { $body -notmatch "\b$_\s*=" })
    if ($miss.Count -eq 0) { $resultFn = $m.Groups[1].Value; break }
    if ($null -eq $bestMissing -or $miss.Count -lt $bestMissing.Count) { $bestMissing = $miss }
}
if (-not $resultFn) {
    $allMiss = @($fields | Where-Object { -not (Get-CodeMatches "\b$_\s*=") })
    Out-Mismatch 'AC2' 'C04-result-fields' "no single function defines all 12 SPEC section 6 fields; fields absent from the whole script: $($allMiss -join ',')" $(if ($allMiss.Count) { $allMiss } else { @('no-single-function') })
} else {
    Out-Ok 'C04-result-fields' "function $resultFn defines all 12 fields"
    $noFn = @($mutating | Where-Object { $b = Get-Block $_; $null -ne $b -and $b -notmatch [regex]::Escape($resultFn) })
    if ($noFn.Count) { Out-Mismatch 'AC2' 'C04-result-used' "mutating actions that do not emit through ${resultFn}: $($noFn -join ',')" $noFn } else { Out-Ok 'C04-result-used' 'every mutating action emits through the result function' }
}
$missSt = @($statuses | Where-Object { -not (Get-CodeMatches "\b$_\b") })
if ($missSt.Count) { Out-Mismatch 'AC2' 'C04-statuses' "status values never produced in code: $($missSt -join ',')" $missSt } else { Out-Ok 'C04-statuses' 'all 5 status values appear in code' }
$warn = @(Get-CodeMatches '\[switch\]\$WarnOnPushFailure')
if ($warn.Count -and -not $resultFn) { Out-Mismatch 'AC2' 'C04-partial-exit' '-WarnOnPushFailure downgrades a push failure to a warning with exit 0; no structured result function, so PARTIAL (non-zero) is never produced' @('WarnOnPushFailure') }
else { Out-Ok 'C04-partial-exit' 'push failure is not downgraded to exit 0 without PARTIAL' }

# ---- anti-patterns ----------------------------------------------------------------
$st = @(Get-CodeMatches 'git stash (push|pop|apply)')
if ($st.Count) { Out-Mismatch 'AC5' 'C05-stash-advice' "git stash push/pop/apply text in code (lines $(Format-LineNums $st))" @(Get-LineSubjects $st) } else { Out-Ok 'C05-stash-advice' 'no git stash advice' }
$au = @(Get-CodeMatches '(Invoke-SSH|Invoke-RcRaw|-RemoteCmd).*--autostash')
if ($au.Count) { Out-Mismatch 'AC5' 'C05-autostash' "command lines that run pull --rebase --autostash (lines $(Format-LineNums $au))" @(Get-LineSubjects $au) } else { Out-Ok 'C05-autostash' 'no --autostash command' }
$aa = @(Get-CodeMatches '(Invoke-SSH|-RemoteCmd).*git add -A(?!\s*--)')
if ($aa.Count) { Out-Mismatch 'AC6' 'C05-add-all' "unscoped git add -A fallback command (lines $(Format-LineNums $aa))" @(Get-LineSubjects $aa) } else { Out-Ok 'C05-add-all' 'no unscoped git add -A command' }
$sshNo = @($code | Where-Object { $_.T -match '&\s*ssh\b' -and $_.T -notmatch 'LogLevel=ERROR' })
if ($sshNo.Count) { Out-Mismatch 'AC8' 'C05-ssh-loglevel' "& ssh without -o LogLevel=ERROR (lines $(Format-LineNums $sshNo))" @(Get-LineSubjects $sshNo) } else { Out-Ok 'C05-ssh-loglevel' 'every & ssh carries LogLevel=ERROR' }

# ---- AC7: silent probe fail-closed ------------------------------------------------
$sil = Get-Function 'Invoke-SSH-Silent'
if ($null -eq $sil) { Out-Ok 'C06-silent-probe' 'no Invoke-SSH-Silent function' }
elseif ($sil -match "LASTEXITCODE\s*-ne\s*0\s*\)\s*\{\s*return\s+''") { Out-Mismatch 'AC7' 'C06-silent-probe' 'Invoke-SSH-Silent returns an empty string on ssh failure (failure is indistinguishable from "absent")' @('Invoke-SSH-Silent') }
else { Out-Ok 'C06-silent-probe' 'Invoke-SSH-Silent does not turn failure into an empty string' }

# ---- AC9 / AC10 -------------------------------------------------------------------
$vp = Get-Block 'verify-published'
if ($null -eq $vp) { Out-Mismatch 'AC9' 'C07-verify-published' 'no verify-published case block' @('verify-published') }
elseif ($vp -notmatch 'merge-base\s+--is-ancestor') { Out-Mismatch 'AC9' 'C07-verify-published' 'verify-published does not use merge-base --is-ancestor (compares HEADs for equality)' @('verify-published') }
else { Out-Ok 'C07-verify-published' 'verify-published uses an ancestor check' }
$nr = Get-Block 'nas-rev-sync'
if ($null -eq $nr) { Out-Info 'C08-nas-rev-sync' 'no nas-rev-sync case block' }
elseif ($nr -match 'git fetch') { Out-Mismatch 'AC10' 'C08-nas-rev-sync' 'nas-rev-sync runs git fetch (updates FETCH_HEAD / remote-tracking refs) although documented read-only' @('nas-rev-sync') }
else { Out-Ok 'C08-nas-rev-sync' 'nas-rev-sync does not run git fetch' }

# ---- AC11: internal documentation / dead code -------------------------------------
$hdr = [regex]::Match($text, '(?m)^#.*?\b(\d+)\s+Actions\b')
if ($hdr.Success -and $actions.Count -gt 0) {
    if ([int]$hdr.Groups[1].Value -ne $actions.Count) { Out-Mismatch 'AC11' 'C09-action-count' "header says $($hdr.Groups[1].Value) Actions, ValidateSet has $($actions.Count)" @('header') } else { Out-Ok 'C09-action-count' 'header action count matches ValidateSet' }
} else { Out-Info 'C09-action-count' 'no "<N> Actions" header phrase' }
$dead = @(Get-CodeMatches '/home/jenkins/claude-skills')
if ($dead.Count) { Out-Mismatch 'AC11' 'C09-dead-claude-skills' "code branches on the claude-skills repo path, which no longer exists (lines $(Format-LineNums $dead))" @(Get-LineSubjects $dead) } else { Out-Ok 'C09-dead-claude-skills' 'no claude-skills dead branches' }
$fpos = [regex]::IsMatch($text, '(?im)-Force\b[^\r\n]*\bbypass\w*\s+BOTH\b[^\r\n]*taxonom')
$fneg = [regex]::IsMatch($text, '(?im)(-Force\s+does\s+NOT\s+bypass|never\s+bypassable\s+by\s+-Force)')
if ($fpos -and $fneg) { Out-Mismatch 'AC11' 'C09-force-contradiction' 'script says -Force bypasses taxonomy in one place and never bypasses it in another' @('Force') } else { Out-Ok 'C09-force-contradiction' 'no -Force taxonomy contradiction' }
$skillPath = Join-Path $SkillRoot 'SKILL.md'
$readmePath = Join-Path $SkillRoot 'README.md'
$skillText = ''; $readmeText = ''
if (Test-Path -LiteralPath $skillPath) { $skillText = Read-Text $skillPath }
if (Test-Path -LiteralPath $readmePath) { $readmeText = Read-Text $readmePath }
$capLine = ($lines | Where-Object { $_ -match 'capabilities\s*=\s*@\(' } | Select-Object -First 1)
$noSkill = @($actions | Where-Object { $skillText -notmatch "(?<![\w-])$([regex]::Escape($_))(?![\w-])" })
if ($noSkill.Count) { Out-Mismatch 'AC11' 'C09-skill-actions' "actions missing from SKILL.md: $($noSkill -join ',')" $noSkill } else { Out-Ok 'C09-skill-actions' 'every action is listed in SKILL.md' }
$noReadme = @($actions | Where-Object { $readmeText -notmatch "(?<![\w-])$([regex]::Escape($_))(?![\w-])" })
if ($noReadme.Count) { Out-Mismatch 'AC11' 'C09-readme-actions' "actions missing from README.md: $($noReadme -join ',')" $noReadme } else { Out-Ok 'C09-readme-actions' 'every action is listed in README.md' }
if ($capLine) {
    $noCap = @($actions | Where-Object { $capLine -notmatch "'$([regex]::Escape($_))'" })
    if ($noCap.Count) { Out-Mismatch 'AC11' 'C09-describe-capabilities' "actions missing from describe capabilities: $($noCap -join ',')" $noCap } else { Out-Ok 'C09-describe-capabilities' 'describe capabilities cover every action' }
}

# ---- AC12: documented contract ----------------------------------------------------
$docs = $skillText + "`n" + $readmeText
if ($docs -notmatch 'safe_next_action') { Out-Mismatch 'AC12' 'C10-safe-next-action' 'README/SKILL do not mention safe_next_action' @('safe_next_action') } else { Out-Ok 'C10-safe-next-action' 'safe_next_action documented' }
if ($docs -notmatch 'Synology-git-backend-SPEC') { Out-Mismatch 'AC12' 'C10-spec-reference' 'README/SKILL do not name Synology-git-backend-SPEC' @('SPEC') } else { Out-Ok 'C10-spec-reference' 'SPEC referenced' }
foreach ($pair in @(@('SKILL.md', $skillText), @('README.md', $readmeText))) {
    $n = 0
    foreach ($l in ($pair[1] -split "`n")) { $n++; if ($l -match '-Force') { Out-Info 'C10-force-mention' "$($pair[0]):$n (judge under sgb-5)" } }
}

# ---- AC13: parallel engine ---------------------------------------------------------
$npv = Join-Path $SkillRoot 'native-publish-verify.ps1'
if (Test-Path -LiteralPath $npv) { Out-Mismatch 'AC13' 'C11-parallel-engine' 'native-publish-verify.ps1 still sits in the skill directory (parallel publish engine, SPEC section 2.1)' @('native-publish-verify.ps1') } else { Out-Ok 'C11-parallel-engine' 'native-publish-verify.ps1 not in the skill directory' }
if ($docs -match 'native-publish-verify') { Out-Mismatch 'AC13' 'C11-parallel-engine-doc' 'README/SKILL still reference native-publish-verify' @('docs') } else { Out-Ok 'C11-parallel-engine-doc' 'docs do not reference native-publish-verify' }

# ---- AC14: version consistency ----------------------------------------------------
$hv = [regex]::Match($lines[0], 'v?(\d+\.\d+\.\d+)')
$dv = [regex]::Match($text, "(?m)^\s*version\s*=\s*'v?(\d+\.\d+\.\d+)'")
$sv = [regex]::Match($skillText, '(?m)^version:\s*v?(\d+\.\d+\.\d+)')
$vs = @($hv, $dv, $sv | ForEach-Object { if ($_.Success) { $_.Groups[1].Value } else { '?' } })
if ($vs -contains '?' -or ($vs | Select-Object -Unique).Count -ne 1) { Out-Mismatch 'AC14' 'C12-version' "versions differ or missing (header=$($vs[0]) describe=$($vs[1]) SKILL=$($vs[2]))" @('version') } else { Out-Ok 'C12-version' "header, describe and SKILL all $($vs[0])" }
if ($BaseRef) {
    $rel = ([IO.Path]::GetFullPath($bePath)).Substring([IO.Path]::GetFullPath($RepoRoot).TrimEnd('\').Length + 1).Replace('\', '/')
    $old = & git -C $RepoRoot show "${BaseRef}:$rel" 2>$null
    if ($LASTEXITCODE -ne 0) { Out-Info 'C12-base-version' "cannot read $rel at BaseRef $BaseRef (local git)" }
    else {
        $oldText = ($old -join "`n")
        $newNorm = $text.Replace("`r`n", "`n").TrimEnd("`n")
        $ov = [regex]::Match(($old | Select-Object -First 1), 'v?(\d+\.\d+\.\d+)').Groups[1].Value
        if ($oldText.TrimEnd("`n") -eq $newNorm) { Out-Info 'C12-base-version' "backend unchanged since BaseRef (v$ov); version-bump rule not yet applicable" }
        elseif ($ov -eq $vs[0]) { Out-Mismatch 'AC14' 'C12-base-version' "backend changed since BaseRef but version still v$ov (BaseRef rule: changed backend must bump version)" @('backend') }
        else { Out-Ok 'C12-base-version' "version bumped v$ov -> v$($vs[0]) since BaseRef" }
    }
} else { Out-Info 'C12-base-version' 'no -BaseRef given; version-bump rule skipped' }

# ---- AC15: tests, markers, runner --------------------------------------------------
$testDir = Join-Path $SkillRoot 'tests'
$tfiles = @()
if (Test-Path -LiteralPath $testDir) { $tfiles = @(Get-ChildItem -LiteralPath $testDir -Filter '*.ps1' -File | Where-Object { $_.Name -notlike 'run-offline*' }) }
$noMode = @(); $noSpec = @(); $cats = @{}; $live = @(); $hard = @()
foreach ($f in $tfiles) {
    $t = Read-Text $f.FullName
    $mm = [regex]::Match($t, '(?m)^#\s*Mode:\s*(Offline|Live)\b')
    if (-not $mm.Success) { $noMode += $f.Name } elseif ($mm.Groups[1].Value -eq 'Live') { $live += $f.Name }
    $sm = [regex]::Matches($t, '(?m)^#\s*SPEC-8\.([1-8])\b')
    if ($sm.Count -eq 0) { $noSpec += $f.Name } else { foreach ($x in $sm) { $cats[$x.Groups[1].Value] = $true } }
    if ($t -match '(?m)^[^#\r\n]*C:\\Users\\[A-Za-z]') { $hard += $f.Name }
}
if ($noMode.Count -or $noSpec.Count) { Out-Mismatch 'AC15' 'C13-test-markers' "test files without '# Mode:' marker: [$($noMode -join ', ')]; without '# SPEC-8.<n>' marker: [$($noSpec -join ', ')]" @($noMode + $noSpec | Select-Object -Unique) } elseif ($tfiles.Count) { Out-Ok 'C13-test-markers' "all $($tfiles.Count) test files carry Mode and SPEC-8 markers" }
$missCat = @(1..8 | Where-Object { -not $cats.ContainsKey("$_") })
if ($missCat.Count) { Out-Mismatch 'AC15' 'C13-categories' "SPEC section 8 categories with no marked test: $($missCat -join ',')" @($missCat | ForEach-Object { "$_" }) } else { Out-Ok 'C13-categories' 'all 8 SPEC section 8 categories have a marked test' }
if ($hard.Count) { Out-Mismatch 'AC15' 'C13-hardcoded-path' "tests hard-code a C:\Users\<name> path: $($hard -join ', ')" $hard } else { Out-Ok 'C13-hardcoded-path' 'no hard-coded user paths in tests' }
$runner = @()
if (Test-Path -LiteralPath $testDir) { $runner = @(Get-ChildItem -LiteralPath $testDir -Recurse -Filter 'run-offline*.ps1' -File) }
if ($runner.Count) { Out-Ok 'C13-offline-runner' "offline runner present ($($runner[0].Name))" } else { Out-Mismatch 'AC15' 'C13-offline-runner' 'no offline-only test runner (tests\**\run-offline*.ps1)' @('run-offline') }
foreach ($l in $live) { Out-Info 'C13-live-test' "$l is Live (not executed by the gate)" }

# ---- AC-NONE: baseline sidecar skipped under a force-style branch ------------------
$sidecarHits = @()
for ($i = 0; $i -lt $code.Count; $i++) {
    if ($code[$i].T -notmatch 'Set-Content.*(basehash|baseHashFile|\$sidecar)') { continue }
    for ($k = [Math]::Max(0, $i - 6); $k -lt $i; $k++) {
        if ($code[$k].T -match 'if\s*\(\s*-not\s+\$Force\s*\)\s*\{') {
            $depth = 0
            for ($q = $k; $q -lt $i; $q++) { $depth += ([regex]::Matches($code[$q].T, '\{')).Count - ([regex]::Matches($code[$q].T, '\}')).Count }
            if ($depth -ge 1) { $sidecarHits += $code[$i]; break }
        }
    }
}
if ($sidecarHits.Count) { Out-Mismatch 'AC-NONE' 'C14-sidecar-under-force' "baseline sidecar (.basehash) is written only when -not `$Force (lines $(($sidecarHits | ForEach-Object { $_.N }) -join ',')); SPEC section 4/8 cat.6 baseline rule; no main-item AC covers it -> amend the main Contract" @(Get-LineSubjects $sidecarHits) }
else { Out-Ok 'C14-sidecar-under-force' 'sidecar is refreshed on every write path' }

# ---- AC16 / AC21: gate artifacts and skill rules ----------------------------------
$hasSection = $skillText -match '(?m)^## SPEC gate \(/sgb-spec-gate\)\s*$'
if (-not $hasSection) { Out-Mismatch 'AC16' 'C15-skill-section' 'SKILL.md lacks "## SPEC gate (/sgb-spec-gate)"' @('SKILL.md') }
else {
    $sec = ($skillText -split '(?m)^## SPEC gate \(/sgb-spec-gate\)\s*$')[1]
    $sec = ($sec -split '(?m)^## ')[0]
    $missQ = @(1..9 | Where-Object { $sec -notmatch "(?<![\w-])sgb-$_(?![\w-])" } | ForEach-Object { "sgb-$_" })
    if ($missQ.Count) { Out-Mismatch 'AC16' 'C15-skill-questions' "gate section lacks questions: $($missQ -join ',')" $missQ } else { Out-Ok 'C15-skill-questions' 'sgb-1..9 all present' }
}
$cmdSrc = Join-Path $RepoRoot 'commands\sgb-spec-gate.md'
if (-not (Test-Path -LiteralPath $cmdSrc)) { Out-Mismatch 'AC16' 'C15-command' 'commands\sgb-spec-gate.md missing' @('sgb-spec-gate.md') } else { Out-Ok 'C15-command' 'commands\sgb-spec-gate.md present' }
$manPath = Join-Path $RepoRoot 'install\manifest\install-items.json'
$entry = $null
if (Test-Path -LiteralPath $manPath) {
    try {
        $man = (Read-Text $manPath) | ConvertFrom-Json
        $arr = if ($man -is [array]) { $man } elseif ($man.items) { $man.items } else { @() }
        $entry = $arr | Where-Object { $_.type -eq 'command' -and "$($_.source_subpath)" -match 'sgb-spec-gate\.md$' } | Select-Object -First 1
    } catch { }
}
if ($entry) { Out-Ok 'C15-manifest' 'install-items.json has the type:command entry' } else { Out-Mismatch 'AC16' 'C15-manifest' 'install-items.json has no type:command entry for sgb-spec-gate.md (or is not valid JSON)' @('install-items.json') }
$dep = Join-Path $DeployRoot 'commands\sgb-spec-gate.md'
if ((Test-Path -LiteralPath $cmdSrc) -and (Test-Path -LiteralPath $dep)) {
    $h1 = (Get-FileHash -LiteralPath $cmdSrc -Algorithm SHA256).Hash; $h2 = (Get-FileHash -LiteralPath $dep -Algorithm SHA256).Hash
    if ($h1 -eq $h2) { Out-Ok 'C15-deployed-copy' 'deployed command copy is byte-equal to source' } else { Out-Mismatch 'AC16' 'C15-deployed-copy' 'deployed command copy differs from source' @('sgb-spec-gate.md') }
} else { Out-Mismatch 'AC16' 'C15-deployed-copy' "deployed copy or source missing ($dep)" @('sgb-spec-gate.md') }

$nonAscii = ($skillText.ToCharArray() | Where-Object { [int]$_ -gt 127 }).Count
if ($nonAscii) { Out-Mismatch 'AC21' 'C16-skill-ascii' "SKILL.md contains $nonAscii non-ASCII characters" @('SKILL.md') } else { Out-Ok 'C16-skill-ascii' 'SKILL.md is ASCII' }
$cl = @(Get-ChildItem -LiteralPath $SkillRoot -Recurse -Filter 'CHECKLIST.md' -File -ErrorAction SilentlyContinue)
$skillFull = [IO.Path]::GetFullPath($SkillRoot).TrimEnd('\')
if ($cl.Count) { Out-Mismatch 'AC21' 'C16-no-checklist' 'a CHECKLIST.md exists under the skill directory' @($cl | ForEach-Object { $_.FullName.Substring($skillFull.Length + 1).Replace('\', '/') }) } else { Out-Ok 'C16-no-checklist' 'no CHECKLIST.md' }

# ---- main-item ACs not statically checkable ---------------------------------------
Out-Info 'C17-dynamic' 'AC3 (retry checks state first), AC4 (second hop PARTIAL), AC17-AC20, AC22-AC24 are not statically checkable: judged by tests, sgb-2..9 and QA'

# ---- baseline mode: compare SUBJECT keys with the committed baseline ---------------
if ($null -ne $baselineKeys) {
    $nowSet = New-Object System.Collections.Generic.HashSet[string]
    foreach ($k in $script:subjectKeys) { [void]$nowSet.Add($k) }
    $newCount = 0; $staleCount = 0
    foreach ($k in $script:subjectKeys) { if (-not $baselineKeys.Contains($k)) { $newCount++; Write-Output "NEW $k" } }
    foreach ($k in $baselineKeys) { if (-not $nowSet.Contains($k)) { $staleCount++; Write-Output "STALE $k" } }
    Write-Output "SUMMARY mismatches=$script:mismatch new=$newCount stale=$staleCount"
    if ($newCount -gt 0) { exit 3 }
    if ($staleCount -gt 0) { exit 4 }
    if ($script:mismatch -gt 0) { exit 1 }
    exit 0
}

Write-Output "SUMMARY mismatches=$script:mismatch"
if ($script:mismatch -gt 0) { exit 1 }
exit 0
