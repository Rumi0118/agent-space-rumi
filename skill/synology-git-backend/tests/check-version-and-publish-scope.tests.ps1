# check-version-and-publish-scope.tests.ps1
# Mode: Offline
# SPEC-8.8  header / describe / SKILL version consistency
# SPEC-8.1  describe capabilities include scoped-add
# Assert:
#   (a) synology-git-backend.ps1 header + describe output + SKILL.md frontmatter all agree on the same version
#   (b) describe capabilities array includes: baseline-guard, scoped-add; and no longer lists the
#       dead taxonomy-rule-engine / auto-skill-sync / pretooluse-version-check (code removed in v2.24.0)
#   (c) publish -Paths implementation contains `$commitPathsArg` block ensuring
#       git commit takes only the -Paths scope (v2.1.0 regression protection)
#
# Exit: 0 pass, 1 fail

$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
$scriptPath = Join-Path $root 'synology-git-backend.ps1'
$skillPath = Join-Path $root 'SKILL.md'
$failures = @()

$expectedVersion = ([regex]::Match((Get-Content -LiteralPath $skillPath -Raw -Encoding UTF8), '(?m)^version:\s*v(\d+\.\d+\.\d+)\s*$')).Groups[1].Value
if (-not $expectedVersion) { Write-Host '[FAIL] cannot read SKILL.md version'; exit 1 }
$requiredCaps = @('baseline-guard','scoped-add')
$retiredCaps = @('taxonomy-rule-engine','auto-skill-sync','pretooluse-version-check')

# (a1) header first-line: `# synology-git-backend.ps1  (vX.Y.Z)`
$firstLine = (Get-Content -LiteralPath $scriptPath -TotalCount 1)
if ($firstLine -notmatch "\(v$([regex]::Escape($expectedVersion))\)") {
    $failures += "script header does not declare (v$expectedVersion); got: $firstLine"
}

# (a2) describe internal version literal
$body = Get-Content -LiteralPath $scriptPath -Raw -Encoding UTF8
if ($body -notmatch "version\s*=\s*'$([regex]::Escape($expectedVersion))'") {
    $failures += "describe body missing version = '$expectedVersion'"
}

# (a3) SKILL.md frontmatter
$sk = Get-Content -LiteralPath $skillPath -Raw -Encoding UTF8
if ($sk -notmatch "(?m)^version:\s*v$([regex]::Escape($expectedVersion))\s*$") {
    $failures += "SKILL.md frontmatter version != v$expectedVersion"
}

# (b) capabilities list includes each required entry
foreach ($cap in $requiredCaps) {
    if ($body -notmatch [regex]::Escape("'$cap'")) {
        $failures += "describe capabilities missing '$cap'"
    }
}

foreach ($cap in $retiredCaps) {
    if ($body -match [regex]::Escape("'$cap'")) {
        $failures += "describe capabilities still lists retired '$cap'"
    }
}

# (c) publish scope: look for `-- $quotedPaths` appended to git commit
if ($body -notmatch 'commit.*-F.*--\s*\$quotedPaths' -and $body -notmatch '\$commitPathsArg') {
    $failures += "publish action missing commit-scoped paths (`$commitPathsArg or explicit -- ` `$quotedPaths` `)"
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] version + capabilities + publish-scope OK"
exit 0
