# verify.ps1 -Root <repo tree> -Branch B1|B2|B3  (offline; exit 0 GREEN, 1 RED)
param([Parameter(Mandatory=$true)][string]$Root,[Parameter(Mandatory=$true)][ValidateSet('B1','B2','B3')][string]$Branch)
$red = @()
function RunSelf([string]$rel) {
    $p = Join-Path $Root $rel
    if (-not (Test-Path -LiteralPath $p)) { $script:red += "missing $rel"; return }
    $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $p 2>&1 | ForEach-Object { "$_" }
    if ($LASTEXITCODE -ne 0) { $script:red += "$rel exit $LASTEXITCODE : $(($o | Select-Object -First 3) -join ' | ')" }
}
function Txt([string]$rel) { $p = Join-Path $Root $rel; if (Test-Path -LiteralPath $p) { [IO.File]::ReadAllText($p, [Text.UTF8Encoding]::new($false)) } else { '' } }
switch ($Branch) {
  'B1' {
    RunSelf 'skill/synology-git-backend/tests/self/upload-guard-behavior.ps1'
    RunSelf 'skill/synology-git-backend/tests/self/upload-guard-static.ps1'
    $s = Txt 'skill/synology-git-backend/synology-git-backend.ps1'
    if ($s -notmatch '(?i)ref-commit=') { $red += 'backend read -Ref does not print ref-commit=' }
  }
  'B2' {
    RunSelf 'skill/synology-agent-script/tests/self/upload-guard-wrapper-base-commit.ps1'
    RunSelf 'skill/synology-agent-script/tests/self/script-version-v1-3-8.ps1'
  }
  'B3' {
    if ((Txt 'project/synology-agent-script-maintain/Synology-git-backend-SPEC.md') -notmatch 'BaseCommit') { $red += 'SPEC has no upload guard / BaseCommit clause' }
    foreach ($f in 'SKILL.md','README.md') { if ((Txt "skill/synology-git-backend/$f") -notmatch 'BaseCommit') { $red += "$f lacks BaseCommit" } }
    if ((Txt 'skill/synology-git-backend/SKILL.md') -notmatch 'ref-commit=<sha>') { $red += 'SKILL.md lacks ref-commit=<sha>' }
    if ((Txt 'skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt') -match 'C13-categories 8') { $red += 'baseline still lists retired C13-categories 8' }
    if ((Txt 'skill/synology-git-backend/tests/read-ref.tests.ps1') -notmatch 'ref-commit') { $red += 'read-ref Live test does not check ref-commit' }
    RunSelf 'skill/synology-git-backend/tests/self/synology-git-backend-spec-gate-no-new.ps1'
  }
}
if ($red.Count) { $red | ForEach-Object { "RED: $_" }; exit 1 }
"GREEN: $Branch all checks pass"; exit 0
