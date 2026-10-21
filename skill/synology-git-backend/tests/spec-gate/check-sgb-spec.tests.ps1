# check-sgb-spec.tests.ps1
# Mode: Offline
# SPEC-8.8
# Fixture self-verification of check-sgb-spec.ps1: a compliant synthetic skill tree must give
# no MISMATCH (exit 0); each deliberate breakage must give its own MISMATCH with the main-item
# AC tag (exit 1). Offline: temp dirs only, local git only for the BaseRef case, no network.
# Usage: check-sgb-spec.tests.ps1      Exit 0 = all GREEN.  ASCII only on purpose.
$ErrorActionPreference = 'Stop'
$gate = Join-Path $PSScriptRoot 'check-sgb-spec.ps1'
$fail = 0
$pass = 0
$mutating = @('write','remove','move','publish','archive-plan','revert-and-sync','push-files','delete-branch','write-commit','remove-commit','nas-commit-native','sync-upload-ahead','rebase-continue')
$readonly = @('status','read','list','describe','rev-parse','diff-paths','find','grep','log','verify-published','nas-rev-sync')
$all = @($readonly[0..2]) + @($mutating[0..3]) + @('describe') + @($mutating[4..12]) + @($readonly[3..10] | Where-Object { $_ -ne 'describe' })
$all = @($all | Select-Object -Unique)

function New-Fixture {
    param([string]$Version = '9.9.9')
    $root = Join-Path ([IO.Path]::GetTempPath()) ("sgbgate-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
    $skill = Join-Path $root 'repo\skill\synology-git-backend'
    foreach ($d in @("$skill\tests", "$root\repo\commands", "$root\repo\install\manifest", "$root\deploy\commands")) { New-Item -ItemType Directory -Force -Path $d | Out-Null }
    $vs = ($all | ForEach-Object { "'$_'" }) -join ','
    $mu = ($mutating | ForEach-Object { "'$_'" }) -join ', '
    $b = New-Object System.Collections.Generic.List[string]
    $b.Add("# synology-git-backend.ps1  (v$Version)")
    $b.Add("# This script has $($all.Count) Actions in total.")
    $b.Add('param(')
    $b.Add("    [ValidateSet($vs)]")
    $b.Add('    [string]$Action,')
    $b.Add('    [switch]$DryRun, [switch]$Force')
    $b.Add(')')
    $b.Add('function Write-SgbResult {')
    $b.Add('    param([string]$Status)')
    $b.Add('    $valid = @(''COMPLETED'',''ALREADY_SYNCED'',''BLOCKED'',''FAILED'',''PARTIAL'')')
    $b.Add('    $r = [ordered]@{ status = $Status; code = ''''; repo = ''''; branch = ''''; action = $Action; requested_paths = @(); commit = ''''; published = $false; verified = $false; side_effects = @(); requires_user_authorization = $false; safe_next_action = '''' }')
    $b.Add('    $r | ConvertTo-Json -Compress')
    $b.Add('}')
    $b.Add('function Invoke-SSH-Silent {')
    $b.Add('    param([string]$RemoteCmd)')
    $b.Add('    $out = & ssh -o LogLevel=ERROR -p 1 host $RemoteCmd 2>$null')
    $b.Add('    if ($LASTEXITCODE -ne 0) { throw ''ssh probe failed'' }')
    $b.Add('    return $out')
    $b.Add('}')
    $b.Add('if ($Action -eq ''describe'') {')
    $b.Add("    `$meta = [ordered]@{ capabilities = @($vs)")
    $b.Add("        version         = '$Version' }")
    $b.Add('    exit 0')
    $b.Add('}')
    $b.Add("`$mutatingActions = @($mu)")
    $b.Add('switch ($Action) {')
    foreach ($a in $all) {
        $b.Add("    '$a' {")
        if ($a -in $mutating) {
            $b.Add('        if ($DryRun) { Write-SgbResult -Status ''BLOCKED''; exit 1 }')
            $b.Add('        Write-SgbResult -Status ''COMPLETED''')
        } elseif ($a -eq 'verify-published') {
            $b.Add('        git merge-base --is-ancestor $c $u')
        } else {
            $b.Add('        Write-Output ok')
        }
        $b.Add('    }')
    }
    $b.Add('}')
    [IO.File]::WriteAllText("$skill\synology-git-backend.ps1", (($b -join "`r`n") + "`r`n"), [Text.UTF8Encoding]::new($false))
    $actionsText = ($all | ForEach-Object { "- $_" }) -join "`n"
    $sk = "---`nname: synology-git-backend`nversion: v$Version`n---`n# synology-git-backend`n`n## Capabilities`n$actionsText`n`n## SPEC gate (/sgb-spec-gate)`n"
    1..9 | ForEach-Object { $sk += "- sgb-${_}: question $_ (see [[gate]])`n" }
    [IO.File]::WriteAllText("$skill\SKILL.md", $sk, [Text.UTF8Encoding]::new($false))
    [IO.File]::WriteAllText("$skill\README.md", "# README`n$actionsText`nResults carry safe_next_action. Spec: Synology-git-backend-SPEC.`n", [Text.UTF8Encoding]::new($false))
    1..8 | ForEach-Object {
        [IO.File]::WriteAllText("$skill\tests\case$_.tests.ps1", "# Mode: Offline`n# SPEC-8.$_`nWrite-Output ok`n", [Text.UTF8Encoding]::new($false))
    }
    [IO.File]::WriteAllText("$skill\tests\run-offline-tests.ps1", "# runs offline tests only`n", [Text.UTF8Encoding]::new($false))
    [IO.File]::WriteAllText("$root\repo\commands\sgb-spec-gate.md", "---`ndescription: gate`n---`n# /sgb-spec-gate`n", [Text.UTF8Encoding]::new($false))
    Copy-Item "$root\repo\commands\sgb-spec-gate.md" "$root\deploy\commands\sgb-spec-gate.md"
    $m = '{"items":[{"id":"sgb-spec-gate","type":"command","source_subpath":"commands/sgb-spec-gate.md","deploy_target":"commands/sgb-spec-gate.md"}]}'
    [IO.File]::WriteAllText("$root\repo\install\manifest\install-items.json", $m, [Text.UTF8Encoding]::new($false))
    [IO.File]::WriteAllText("$root\SPEC.md", "# spec`n", [Text.UTF8Encoding]::new($false))
    return $root
}

function New-GitBase {
    param([string]$Repo)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        & git -C $Repo init -q 2>&1 | Out-Null
        & git -C $Repo -c core.autocrlf=false add -A 2>&1 | Out-Null
        & git -C $Repo -c core.autocrlf=false -c user.name=t -c user.email=t@t commit -q -m base 2>&1 | Out-Null
        return (& git -C $Repo rev-parse HEAD 2>$null).Trim()
    } finally { $ErrorActionPreference = $prev }
}

function Edit-Fixture {
    param([string]$Root, [string]$RelPath, [scriptblock]$Edit)
    $p = Join-Path $Root $RelPath
    $t = [IO.File]::ReadAllText($p)
    $t2 = & $Edit $t
    [IO.File]::WriteAllText($p, $t2, [Text.UTF8Encoding]::new($false))
}

function Invoke-Gate {
    param([string]$Root, [string]$BaseRef = '', [string]$BaselineFile = '')
    $a = @('-NoProfile', '-File', $gate, '-SpecPath', "$Root\SPEC.md", '-DeployRoot', "$Root\deploy", '-SkillRoot', "$Root\repo\skill\synology-git-backend", '-RepoRoot', "$Root\repo")
    if ($BaseRef) { $a += @('-BaseRef', $BaseRef) }
    if ($BaselineFile) { $a += @('-BaselineFile', $BaselineFile) }
    $out = & powershell @a 2>&1
    return [pscustomobject]@{ Code = $LASTEXITCODE; Text = (($out | ForEach-Object { "$_" }) -join "`n") }
}

function Assert-Case {
    param([string]$Name, $Result, [int]$WantCode, [string]$WantPattern)
    $ok = ($Result.Code -eq $WantCode)
    if ($WantPattern -and ($Result.Text -notmatch $WantPattern)) { $ok = $false }
    if ($ok) { $script:pass++; Write-Output "GREEN $Name" }
    else { $script:fail++; Write-Output "RED   $Name (exit $($Result.Code), want $WantCode, pattern '$WantPattern')"; Write-Output $Result.Text }
}

$B = 'synology-git-backend.ps1'
$S = "repo\skill\synology-git-backend"

# T0 compliant fixture: no MISMATCH, exit 0
$r = New-Fixture
Assert-Case 'compliant fixture exits 0 with no MISMATCH' (Invoke-Gate $r) 0 '^(?s)(?!.*MISMATCH )'
$ok0 = Invoke-Gate $r
if ($ok0.Text -notmatch '(?m)^OK ') { $fail++; Write-Output 'RED   compliant fixture prints no OK lines' } else { $pass++; Write-Output 'GREEN compliant fixture prints OK lines' }
Remove-Item -Recurse -Force $r

# usage error: missing SpecPath exits 2
$out = & powershell -NoProfile -File $gate -SpecPath 'Z:\no\such\spec.md' 2>&1
Assert-Case 'missing SPEC file is a usage error (exit 2)' ([pscustomobject]@{ Code = $LASTEXITCODE; Text = ($out -join "`n") }) 2 ''

# breakage cases: name, relpath, edit, expected pattern
$cases = @(
    @{ n = 'mutating action without DryRun handling (AC1)'; f = "$S\$B"; e = { param($t) $t.Replace("        if (`$DryRun) { Write-SgbResult -Status 'BLOCKED'; exit 1 }`r`n        Write-SgbResult -Status 'COMPLETED'`r`n    }`r`n    'remove' {", "        Write-SgbResult -Status 'COMPLETED'`r`n    }`r`n    'remove' {") }; p = 'MISMATCH AC1 .*write' }
    @{ n = 'rebase-continue missing from mutatingActions (AC1)'; f = "$S\$B"; e = { param($t) $t.Replace(", 'rebase-continue')", ')') }; p = 'MISMATCH AC1 .*rebase-continue' }
    @{ n = 'new action in ValidateSet is unclassified (AC1)'; f = "$S\$B"; e = { param($t) $t -replace "'\)\]\r?\n(\s+\[string\]\`$Action)", "','brand-new')]`r`n`$1" }; p = 'MISMATCH AC1 C02-classified .*brand-new' }
    @{ n = 'result field removed (AC2)'; f = "$S\$B"; e = { param($t) $t.Replace('safe_next_action = ''''', 'x = ''''') }; p = 'MISMATCH AC2 .*safe_next_action' }
    @{ n = 'status value removed (AC2)'; f = "$S\$B"; e = { param($t) $t.Replace("'ALREADY_SYNCED',", '') }; p = 'MISMATCH AC2 .*ALREADY_SYNCED' }
    @{ n = 'WarnOnPushFailure exit-0 downgrade without result function (AC2)'; f = "$S\$B"; e = { param($t) $t.Replace('safe_next_action = ''''', 'x = ''''') +"`r`n[switch]`$WarnOnPushFailure`r`n" }; p = 'MISMATCH AC2 .*WarnOnPushFailure' }
    @{ n = 'git stash advice returns (AC5)'; f = "$S\$B"; e = { param($t) $t + "Write-Output 'ssh ... git stash push -u'`r`n" }; p = 'MISMATCH AC5 .*stash' }
    @{ n = 'autostash command returns (AC5)'; f = "$S\$B"; e = { param($t) $t + "Invoke-SSH -RemoteCmd 'git pull --rebase --autostash origin x'`r`n" }; p = 'MISMATCH AC5 .*autostash' }
    @{ n = 'git add -A fallback returns (AC6)'; f = "$S\$B"; e = { param($t) $t + "Invoke-SSH -RemoteCmd `"cd `$r && git add -A`" -Desc 'x'`r`n" }; p = 'MISMATCH AC6' }
    @{ n = 'silent ssh probe returns empty on failure (AC7)'; f = "$S\$B"; e = { param($t) $t.Replace("throw 'ssh probe failed'", "return ''") }; p = 'MISMATCH AC7' }
    @{ n = 'ssh without LogLevel=ERROR (AC8)'; f = "$S\$B"; e = { param($t) $t + "& ssh -p 1 host 'rm -f x' 2>`$null`r`n" }; p = 'MISMATCH AC8' }
    @{ n = 'verify-published lacks ancestor check (AC9)'; f = "$S\$B"; e = { param($t) $t.Replace('git merge-base --is-ancestor $c $u', 'git rev-parse HEAD') }; p = 'MISMATCH AC9' }
    @{ n = 'nas-rev-sync fetches (AC10)'; f = "$S\$B"; e = { param($t) $t.Replace("    'nas-rev-sync' {`r`n        Write-Output ok", "    'nas-rev-sync' {`r`n        Invoke-SSH -RemoteCmd 'git fetch -q origin m'") }; p = 'MISMATCH AC10' }
    @{ n = 'header action count wrong (AC11)'; f = "$S\$B"; e = { param($t) $t -replace 'has \d+ Actions', 'has 17 Actions' }; p = 'MISMATCH AC11 .*17' }
    @{ n = 'dead claude-skills branch (AC11)'; f = "$S\$B"; e = { param($t) $t + "if (`$RemoteRoot -eq '/home/jenkins/claude-skills') { return }`r`n" }; p = 'MISMATCH AC11 .*claude-skills' }
    @{ n = 'Force scope contradiction (AC11)'; f = "$S\$B"; e = { param($t) $t + "# taxonomy never bypassable by -Force`r`n`$m = 'pass -Force to bypass BOTH taxonomy and baseline guards'`r`n" }; p = 'MISMATCH AC11 .*Force' }
    @{ n = 'action missing from SKILL (AC11)'; f = "$S\SKILL.md"; e = { param($t) $t.Replace('- rebase-continue', '- other') }; p = 'MISMATCH AC11 .*rebase-continue' }
    @{ n = 'safe_next_action undocumented (AC12)'; f = "$S\README.md"; e = { param($t) $t.Replace('safe_next_action', 'next') }; p = 'MISMATCH AC12' }
    @{ n = 'native-publish-verify.ps1 present (AC13)'; f = "$S\native-publish-verify.ps1"; e = { param($t) '# parallel engine' }; p = 'MISMATCH AC13' }
    @{ n = 'describe version differs (AC14)'; f = "$S\$B"; e = { param($t) $t.Replace("version         = '9.9.9'", "version         = '9.9.8'") }; p = 'MISMATCH AC14' }
    @{ n = 'SKILL version differs (AC14)'; f = "$S\SKILL.md"; e = { param($t) $t.Replace('version: v9.9.9', 'version: v9.9.8') }; p = 'MISMATCH AC14' }
    @{ n = 'test marker category missing (AC15)'; f = "$S\tests\case3.tests.ps1"; e = { param($t) $t.Replace('# SPEC-8.3', '# nothing') }; p = 'MISMATCH AC15 .*3' }
    @{ n = 'test Mode marker missing (AC15)'; f = "$S\tests\case2.tests.ps1"; e = { param($t) $t.Replace('# Mode: Offline', '# none') }; p = 'MISMATCH AC15 .*case2' }
    @{ n = 'hard-coded user path in a test (AC15)'; f = "$S\tests\case1.tests.ps1"; e = { param($t) $t + ('$p = ''C:' + '\Users\someone\x''' + "`n") }; p = 'MISMATCH AC15 .*case1' }
    @{ n = 'deployed command copy differs (AC16)'; f = 'deploy\commands\sgb-spec-gate.md'; e = { param($t) $t + 'drift' }; p = 'MISMATCH AC16' }
    @{ n = 'manifest entry missing (AC16)'; f = 'repo\install\manifest\install-items.json'; e = { param($t) '{"items":[]}' }; p = 'MISMATCH AC16' }
    @{ n = 'SKILL gate question missing (AC16)'; f = "$S\SKILL.md"; e = { param($t) $t.Replace('- sgb-7:', '- other-7:') }; p = 'MISMATCH AC16 .*sgb-7' }
    @{ n = 'non-ASCII in SKILL (AC21)'; f = "$S\SKILL.md"; e = { param($t) $t + [string][char]0x4E2D + "`n" }; p = 'MISMATCH AC21' }
    @{ n = 'CHECKLIST.md created (AC21)'; f = "$S\CHECKLIST.md"; e = { param($t) '# x' }; p = 'MISMATCH AC21' }
)
$subjectGaps = @()
$subjectNonAscii = @()
foreach ($c in $cases) {
    $r = New-Fixture
    $target = Join-Path $r $c.f
    if (-not (Test-Path $target)) { [IO.File]::WriteAllText($target, '', [Text.UTF8Encoding]::new($false)) }
    Edit-Fixture -Root $r -RelPath $c.f -Edit $c.e
    $g = Invoke-Gate $r
    Assert-Case $c.n $g 1 $c.p
    # every MISMATCH needs at least one SUBJECT line with the same check-id; SUBJECT text stays ASCII
    $subIds = @([regex]::Matches($g.Text, '(?m)^SUBJECT (\S+) ') | ForEach-Object { $_.Groups[1].Value })
    foreach ($m in [regex]::Matches($g.Text, '(?m)^MISMATCH \S+ (\S+) ')) { if ($m.Groups[1].Value -notin $subIds) { $subjectGaps += "$($c.n): $($m.Groups[1].Value)" } }
    foreach ($m in [regex]::Matches($g.Text, '(?m)^SUBJECT .*$')) { if ($m.Value -match '[^\x20-\x7E]') { $subjectNonAscii += $m.Value } }
    Remove-Item -Recurse -Force $r
}
if ($subjectGaps.Count -eq 0) { $pass++; Write-Output 'GREEN every MISMATCH line has a same-check-id SUBJECT line (all breakage cases)' } else { $fail++; Write-Output "RED   MISMATCH without SUBJECT: $($subjectGaps -join '; ')" }
if ($subjectNonAscii.Count -eq 0) { $pass++; Write-Output 'GREEN SUBJECT lines are ASCII' } else { $fail++; Write-Output "RED   non-ASCII SUBJECT: $($subjectNonAscii -join '; ')" }

# ---- baseline mode (-BaselineFile): cases a-h -------------------------------------
function Get-SubjectFile {
    param($GateResult, [string]$Path)
    $ls = @([regex]::Matches($GateResult.Text, '(?m)^SUBJECT (.+)$') | ForEach-Object { $_.Groups[1].Value.TrimEnd("`r") })
    [IO.File]::WriteAllText($Path, ((@('# fixture baseline') + $ls) -join "`n") + "`n", [Text.UTF8Encoding]::new($false))
}
function Add-NewMutatingAction {
    param([string]$Root, [string]$Name)
    Edit-Fixture -Root $Root -RelPath "$S\$B" -Edit {
        param($t)
        $t = $t.Replace("'nas-rev-sync')", "'nas-rev-sync','$Name')")
        $t = $t.Replace("'rebase-continue')", "'rebase-continue', '$Name')")
        $t = [regex]::Replace($t, 'has (\d+) Actions', { param($m) "has $([int]$m.Groups[1].Value + 1) Actions" })
        $t = $t.TrimEnd()
        $t = $t.Substring(0, $t.Length - 1) + "    '$Name' {`r`n        Write-SgbResult -Status 'COMPLETED'`r`n    }`r`n}`r`n"
        $t
    }
    Edit-Fixture -Root $Root -RelPath "$S\SKILL.md" -Edit { param($t) $t.Replace("`n`n## SPEC gate", "`n- $Name`n`n## SPEC gate") }
    Edit-Fixture -Root $Root -RelPath "$S\README.md" -Edit { param($t) $t + "- $Name`n" }
}
$noDryEdit = { param($t) $t.Replace("        if (`$DryRun) { Write-SgbResult -Status 'BLOCKED'; exit 1 }`r`n        Write-SgbResult -Status 'COMPLETED'`r`n    }`r`n    'remove' {", "        Write-SgbResult -Status 'COMPLETED'`r`n    }`r`n    'remove' {") }
$bl = Join-Path ([IO.Path]::GetTempPath()) ("sgbgate-bl-" + [guid]::NewGuid().ToString('N').Substring(0, 8) + '.txt')

# (a) new mutating action that never reads DryRun, existing violation already in the baseline
$r = New-Fixture
Edit-Fixture -Root $r -RelPath "$S\$B" -Edit $noDryEdit
Get-SubjectFile (Invoke-Gate $r) $bl
Add-NewMutatingAction $r 'brand-new'
$g = Invoke-Gate $r '' $bl
Assert-Case 'baseline (a): new action without DryRun gives NEW C03-dryrun and exit 3' $g 3 '(?m)^NEW C03-dryrun brand-new\s*$'
if ($g.Text -match '(?m)^NEW C03-dryrun write\s*$') { $fail++; Write-Output 'RED   baseline (a): already-baselined write was reported NEW' } else { $pass++; Write-Output 'GREEN baseline (a): already-baselined write is not NEW' }
Remove-Item -Recurse -Force $r

# (b) new test file without markers
$r = New-Fixture
Get-SubjectFile (Invoke-Gate $r) $bl
[IO.File]::WriteAllText("$r\$S\tests\case9.tests.ps1", "Write-Output ok`n", [Text.UTF8Encoding]::new($false))
Assert-Case 'baseline (b): new test file without markers gives NEW C13-test-markers case9 and exit 3' (Invoke-Gate $r '' $bl) 3 '(?m)^NEW C13-test-markers case9\.tests\.ps1\s*$'
Remove-Item -Recurse -Force $r

# (c) one baselined violation fixed: STALE, exit 4
$r = New-Fixture
Edit-Fixture -Root $r -RelPath "$S\$B" -Edit $noDryEdit
Get-SubjectFile (Invoke-Gate $r) $bl
Remove-Item -Recurse -Force $r
$r = New-Fixture
Assert-Case 'baseline (c): fixed violation gives STALE C03-dryrun write and exit 4' (Invoke-Gate $r '' $bl) 4 '(?m)^STALE C03-dryrun write\s*$'
Remove-Item -Recurse -Force $r

# (d) unchanged: exit 1, no NEW / STALE
$r = New-Fixture
Edit-Fixture -Root $r -RelPath "$S\$B" -Edit $noDryEdit
Get-SubjectFile (Invoke-Gate $r) $bl
Assert-Case 'baseline (d): unchanged tree exits 1 with no NEW or STALE' (Invoke-Gate $r '' $bl) 1 '^(?s)(?!.*(?m)^(NEW|STALE) )'
Remove-Item -Recurse -Force $r

# (e) baseline file missing: usage error
$r = New-Fixture
Assert-Case 'baseline (e): missing baseline file exits 2' (Invoke-Gate $r '' (Join-Path ([IO.Path]::GetTempPath()) 'sgbgate-no-such-baseline.txt')) 2 'USAGE'
Remove-Item -Recurse -Force $r

# (f) without -BaselineFile: no NEW / STALE output, same exit codes as before
$r = New-Fixture
Edit-Fixture -Root $r -RelPath "$S\$B" -Edit $noDryEdit
Assert-Case 'baseline (f): without -BaselineFile exit stays 1 and no NEW/STALE line' (Invoke-Gate $r) 1 '^(?s)(?!.*(?m)^(NEW|STALE) )(?=.*MISMATCH AC1 C03-dryrun)'
Remove-Item -Recurse -Force $r
$r = New-Fixture
Assert-Case 'baseline (f): without -BaselineFile compliant tree still exits 0' (Invoke-Gate $r) 0 '^(?s)(?!.*(?m)^(NEW|STALE) )'
Remove-Item -Recurse -Force $r

# (g) shifting a violating code line down gives neither NEW nor STALE
$r = New-Fixture
Edit-Fixture -Root $r -RelPath "$S\$B" -Edit { param($t) $t + "Write-Output 'ssh ... git stash push -u'`r`n" }
Get-SubjectFile (Invoke-Gate $r) $bl
Edit-Fixture -Root $r -RelPath "$S\$B" -Edit { param($t) $t.Replace("`r`nparam(", "`r`n`r`n`r`n`r`nparam(") }
Assert-Case 'baseline (g): line shift gives no NEW or STALE and exit 1' (Invoke-Gate $r '' $bl) 1 '^(?s)(?!.*(?m)^(NEW|STALE) )(?=.*MISMATCH AC5 C05-stash-advice)'
Remove-Item -Recurse -Force $r
Remove-Item -Force $bl -ErrorAction SilentlyContinue

# (h) compliant tree with an empty baseline file (comment + blank lines only): no MISMATCH, no NEW, no STALE, exit 0
$r = New-Fixture
[IO.File]::WriteAllText($bl, "# fixture baseline (empty)`n`n   `n# another comment`n`n", [Text.UTF8Encoding]::new($false))
Assert-Case 'baseline (h): compliant tree with an empty baseline (blank and comment lines ignored) exits 0 with no MISMATCH, NEW or STALE' (Invoke-Gate $r '' $bl) 0 '^(?s)(?!.*(?m)^(NEW|STALE|MISMATCH) )'
Remove-Item -Recurse -Force $r
Remove-Item -Force $bl -ErrorAction SilentlyContinue

# (i) NEW and STALE at the same time: exit 3 (NEW wins), both lines printed
$r = New-Fixture
Edit-Fixture -Root $r -RelPath "$S\$B" -Edit $noDryEdit
Get-SubjectFile (Invoke-Gate $r) $bl
Remove-Item -Recurse -Force $r
$r = New-Fixture
[IO.File]::WriteAllText("$r\$S\tests\case9.tests.ps1", "Write-Output ok`n", [Text.UTF8Encoding]::new($false))
Assert-Case 'baseline (i): NEW and STALE together exit 3 and print both' (Invoke-Gate $r '' $bl) 3 '^(?s)(?=.*(?m)^NEW C13-test-markers case9\.tests\.ps1\s*$)(?=.*(?m)^STALE C03-dryrun write\s*$)'
Remove-Item -Recurse -Force $r
Remove-Item -Force $bl -ErrorAction SilentlyContinue

# (j) the committed baseline file is pure ASCII
$committed = Join-Path $PSScriptRoot 'baseline-subjects.txt'
if (-not (Test-Path $committed)) { $fail++; Write-Output 'RED   baseline (j): committed baseline-subjects.txt is missing' }
elseif ([IO.File]::ReadAllBytes($committed) | Where-Object { $_ -gt 127 }) { $fail++; Write-Output 'RED   baseline (j): committed baseline-subjects.txt has non-ASCII bytes' }
else { $pass++; Write-Output 'GREEN baseline (j): committed baseline-subjects.txt is pure ASCII' }

# sidecar under -Force (AC-NONE): write block records the baseline sidecar only when -not $Force
$r = New-Fixture
Edit-Fixture -Root $r -RelPath "$S\$B" -Edit { param($t) $t + "if (-not `$Force) {`r`n    `$h = 'x'`r`n    if (`$h) { Set-Content -Path `$baseHashFile -Value `$h }`r`n}`r`n" }
Assert-Case 'sidecar write skipped under Force (AC-NONE)' (Invoke-Gate $r) 1 'MISMATCH AC-NONE'
Remove-Item -Recurse -Force $r

# BaseRef: backend changed vs BaseRef but version not bumped (AC14); bumped passes
$r = New-Fixture
$repo = "$r\repo"
$base = New-GitBase $repo
Edit-Fixture -Root $r -RelPath "$S\$B" -Edit { param($t) $t + "# touched`r`n" }
Assert-Case 'changed backend without version bump (AC14)' (Invoke-Gate $r $base) 1 'MISMATCH AC14 .*BaseRef'
Remove-Item -Recurse -Force $r

$r = New-Fixture
$repo = "$r\repo"
$base = New-GitBase $repo
Edit-Fixture -Root $r -RelPath "$S\$B" -Edit { param($t) $t.Replace('9.9.9', '9.9.10') + "# touched`r`n" }
Edit-Fixture -Root $r -RelPath "$S\SKILL.md" -Edit { param($t) $t.Replace('9.9.9', '9.9.10') }
Assert-Case 'changed backend with version bump passes (AC14)' (Invoke-Gate $r $base) 0 '^(?s)(?!.*MISMATCH )'
Remove-Item -Recurse -Force $r

# tracked-file purity: the gate does not write into the fixture tree
$r = New-Fixture
$before = (Get-ChildItem -Recurse -File $r | Sort-Object FullName | ForEach-Object { "$($_.FullName)|$($_.Length)|$($_.LastWriteTimeUtc.Ticks)" }) -join "`n"
$null = Invoke-Gate $r
$after = (Get-ChildItem -Recurse -File $r | Sort-Object FullName | ForEach-Object { "$($_.FullName)|$($_.Length)|$($_.LastWriteTimeUtc.Ticks)" }) -join "`n"
if ($before -eq $after) { $pass++; Write-Output 'GREEN gate leaves the inspected tree unchanged' } else { $fail++; Write-Output 'RED   gate modified the inspected tree' }
Remove-Item -Recurse -Force $r

# offline: gate source has no network/remote commands
$src = [IO.File]::ReadAllText($gate)
if ($src -match '(?m)^[^#\r\n]*\b(scp|Invoke-WebRequest|Invoke-RestMethod|curl|wget)\b' -or $src -match '(?m)^\s*&\s*ssh\b') { $fail++; Write-Output 'RED   gate source contains a network command' } else { $pass++; Write-Output 'GREEN gate source has no network command' }

Write-Output "SPEC-GATE-TESTS: green=$pass red=$fail"
if ($fail -gt 0) { exit 1 }
exit 0
