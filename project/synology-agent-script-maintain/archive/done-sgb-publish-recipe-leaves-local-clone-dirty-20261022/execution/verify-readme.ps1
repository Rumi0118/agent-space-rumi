# verify-readme.ps1 -Root <repo root> [-BaseRef 4ec203a] [-Index N]   (offline; exit 0 = yes, 1 = no)
# Without -Index (Contract criterion 14): comparing skill/synology-git-backend/README.md against the base by `git diff -U0`,
# no line is removed or added except lines of the one bullet that starts with '- Header ' + the two CJK characters for 'version'
# (the version-sentence bullet), and that bullet contains v2.23.0.
# With -Index N (coverage pass): README bullet N (lines '^- .+$') equals the base's bullet N, except the version-sentence bullet,
# which may only differ as criterion 14 allows.
param([Parameter(Mandatory = $true)][string]$Root, [string]$BaseRef = '4ec203a', [int]$Index = -1)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$rel = 'skill/synology-git-backend/README.md'
$ver = -join @([char]0x7248, [char]0x672C)
$marker = '- Header ' + $ver
function Bullets([string]$text) { return @($text -split "`r?`n" | Where-Object { $_ -match '^- .+$' }) }
$base = (& git -C $Root show "${BaseRef}:$rel" 2>$null) -join "`n"
$cur = [IO.File]::ReadAllText((Join-Path $Root $rel), [Text.UTF8Encoding]::new($false))
if ($Index -ge 0) {
    $bb = Bullets $base; $cb = Bullets $cur
    if ($Index -ge $bb.Count) { "RED: no bullet $Index at base"; exit 1 }
    if ($Index -ge $cb.Count) { "RED: bullet $Index missing now"; exit 1 }
    $a = $bb[$Index].TrimEnd(); $b = $cb[$Index].TrimEnd()
    if ($a -ne $b -and -not ($a.StartsWith($marker) -and $b.StartsWith($marker) -and $b.Contains('v2.23.0'))) { "RED: bullet $Index changed beyond the version-sentence bullet"; exit 1 }
    'GREEN'; exit 0
}
$red = @()
$d = @(& git -C $Root diff -U0 --no-color $BaseRef -- $rel 2>&1 | ForEach-Object { "$_" })
$changed = @($d | Where-Object { $_ -match '^[-+]' -and $_ -notmatch '^(---|\+\+\+) ' })
if ($changed.Count -eq 0) { $red += 'no changed line in README.md' }
$addedHasVer = $false
foreach ($l in $changed) {
    $body = $l.Substring(1)
    if (-not $body.StartsWith($marker)) { $red += "a changed line is not the version-sentence bullet: $($body.Substring(0, [Math]::Min(80, $body.Length)))"; continue }
    if ($l[0] -eq '+' -and $body.Contains('v2.23.0')) { $addedHasVer = $true }
}
if (-not $addedHasVer) { $red += 'the version-sentence bullet does not contain v2.23.0' }
if ($red.Count) { $red | ForEach-Object { "RED: $_" }; exit 1 }
"GREEN: $($changed.Count) changed lines, all the version-sentence bullet, which contains v2.23.0"
exit 0
