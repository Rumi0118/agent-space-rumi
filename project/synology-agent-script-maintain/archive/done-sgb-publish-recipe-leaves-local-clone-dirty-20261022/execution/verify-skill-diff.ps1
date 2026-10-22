# verify-skill-diff.ps1 -Root <repo root> [-BaseRef 4ec203a]   (offline; exit 0 = yes, 1 = no)
# Contract criteria 12 and 13: comparing skill/synology-git-backend/SKILL.md against the base by `git diff -U0`,
#  12. every removed line and every added line is the frontmatter `version:` line or the line of the sync-upload-ahead bullet
#      (the line that starts with '- **`sync-upload-ahead` action');
#  13. the added lines of that bullet together contain the literal strings Restore-PublishedLocalCopies, RESTORED: and LEFT:.
param([Parameter(Mandatory = $true)][string]$Root, [string]$BaseRef = '4ec203a')
$red = @()
$d = @(& git -C $Root diff -U0 --no-color $BaseRef -- 'skill/synology-git-backend/SKILL.md' 2>&1 | ForEach-Object { "$_" })
$changed = @($d | Where-Object { $_ -match '^[-+]' -and $_ -notmatch '^(---|\+\+\+) ' })
if ($changed.Count -eq 0) { $red += 'no changed line in SKILL.md' }
$marker = '- **`sync-upload-ahead` action'
$addedBullet = ''
foreach ($l in $changed) {
    $body = $l.Substring(1)
    if ($body -match '^version: ') { continue }
    if ($body.StartsWith($marker)) { if ($l[0] -eq '+') { $addedBullet += $body + "`n" }; continue }
    $red += "criterion 12: a changed line is neither the version line nor the sync-upload-ahead bullet: $($l.Substring(0, [Math]::Min(120, $l.Length)))"
}
foreach ($s in 'Restore-PublishedLocalCopies', 'RESTORED:', 'LEFT:') {
    if (-not $addedBullet.Contains($s)) { $red += "criterion 13: the added bullet lines do not contain '$s'" }
}
if ($red.Count) { $red | ForEach-Object { "RED: $_" }; exit 1 }
"GREEN: $($changed.Count) changed lines, all version or sync-upload-ahead bullet; bullet holds Restore-PublishedLocalCopies, RESTORED:, LEFT:"
exit 0
