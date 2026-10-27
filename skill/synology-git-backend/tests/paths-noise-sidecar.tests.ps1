# paths-noise-sidecar.tests.ps1
# Mode: Offline
# SPEC-8.2  publish scope: no -Paths fails closed (no git add -A fallback); -IgnoreNoise leaves out-of-scope dirty files and the stash list untouched
# SPEC-8.6  concurrent / stale baseline: after a -Force upload the .basehash sidecar holds the hash of what was uploaded; -BaseCommit guard not waived
# Contract AC5 (-IgnoreNoise: no pull --rebase --autostash, no stash advice), AC6 (publish family needs -Paths), AC25 (sidecar under -Force).
# Runs against the shared offline fixture (bare upstream + non-bare NAS tree + ssh/scp stub).
#   P1  publish with no -Paths                -> BLOCKED exit 2 (ARGUMENT_INVALID), no commit, file left alone
#   P2  publish dry-run with no -Paths        -> BLOCKED exit 2 (same contract as the real run)
#   P3  nas-commit-native with no -Paths      -> BLOCKED exit 2, no commit; with -Paths it commits only that path
#   P4  nas-commit-native dry-run, no -Paths  -> BLOCKED exit 2
#   P5  source: no unscoped git add -A, success messages name -Paths
#   N1  -IgnoreNoise, tracked noise dirty + a stash entry, upstream not moved -> COMPLETED; noise bytes, status and stash list unchanged
#   N2  same but upstream moved, push rejected -> PARTIAL exit 3; noise bytes, status and stash list unchanged; no autostash anywhere
#   N3  no noise, upstream moved -> plain pull --rebase integrates it, COMPLETED
#   N4  refusal text (no -IgnoreNoise) offers no stash advice; tree unchanged
#   N5  source: no --autostash / git stash in code lines
#   F1  write -Force: .basehash written with the sha256 of the uploaded file
#   F2  write-commit -Force: same;  F3 sync-upload-ahead -Force: same
#   F4  -Force still does not waive the -BaseCommit guard (illegal -BaseCommit is refused, no sidecar)
#   G1  AC25: write -Force of a new file, sidecar matches the uploaded bytes
#   G2  AC25: a normal write of the same file right after the forced one is COMPLETED (not refused as stale); sidecar and NAS tree match the new bytes
#   G3  AC25: two forced uploads then a normal upload: COMPLETED, sidecar follows the last upload
#   G4  control: a real NAS-side change after a forced upload is still refused as stale by the normal upload
# ASCII only. Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'fixtures\offline-fixture.ps1')
$backend = Join-Path (Split-Path $PSScriptRoot -Parent) 'synology-git-backend.ps1'
$u8 = [Text.UTF8Encoding]::new($false)
$script:fail = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') { if ($ok) { Write-Host "PASS $name" } else { Write-Host "FAIL $name $detail"; $script:fail++ } }
function Up([string]$d, [string[]]$a) { (& git -C $d @a 2>&1 | ForEach-Object { "$_" }) -join "`n" }
function Get-Result($r) {
    $last = @($r.Output | Where-Object { "$_".Trim() -ne '' }) | Select-Object -Last 1
    try { return ("$last" | ConvertFrom-Json) } catch { return $null }
}
function Txt($r) { ($r.Output -join "`n") }
function Peer-Push($fx, [string]$name, [string]$content) {
    $peer = Join-Path $fx.Root 'peer'
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try {
        if (-not (Test-Path -LiteralPath $peer)) { & git -c core.autocrlf=false clone -q $fx.Upstream $peer 2>&1 | Out-Null }
        [IO.File]::WriteAllText((Join-Path $peer $name), $content, $u8)
        & git -C $peer add -- $name 2>&1 | Out-Null
        & git -C $peer -c user.name=peer -c user.email=peer@example.com commit -q -m "peer $name" 2>&1 | Out-Null
        & git -C $peer push -q origin HEAD 2>&1 | Out-Null
    } finally { $ErrorActionPreference = $prev }
}
function Sha256([string]$p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash.ToLower() }

# ---------------- P: publish family needs -Paths ----------------
$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" }
try {
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'a.txt'), "A`n", $u8)
    $head0 = (Up $fx.Nas @('rev-parse', 'HEAD')).Trim()
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Message', 'no paths')
    $res = Get-Result $r
    Check 'P1 publish with no -Paths: BLOCKED, exit 2' (($r.ExitCode -eq 2) -and $null -ne $res -and $res.status -eq 'BLOCKED') "exit=$($r.ExitCode) $(Txt $r)"
    Check 'P1 publish with no -Paths: no commit, no staging, file left as it was' (((Up $fx.Nas @('rev-parse', 'HEAD')).Trim() -eq $head0) -and ((Up $fx.Nas @('status', '--porcelain')) -match '\?\? a\.txt') -and ((Txt $r) -notmatch 'git add -A'))
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Message', 'no paths', '-DryRun')
    $res = Get-Result $r
    Check 'P2 publish -DryRun with no -Paths: BLOCKED, exit 2' (($r.ExitCode -eq 2) -and $null -ne $res -and $res.status -eq 'BLOCKED') "exit=$($r.ExitCode) $(Txt $r)"

    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action nas-commit-native -BackendArgs @('-BranchName', 'master', '-Message', 'native', '-SkipRebase')
    $res = Get-Result $r
    Check 'P3 nas-commit-native with no -Paths: BLOCKED, exit 2, no commit' (($r.ExitCode -eq 2) -and $null -ne $res -and $res.status -eq 'BLOCKED' -and ((Up $fx.Nas @('rev-parse', 'HEAD')).Trim() -eq $head0)) "exit=$($r.ExitCode) $(Txt $r)"
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action nas-commit-native -BackendArgs @('-BranchName', 'master', '-Message', 'native', '-DryRun')
    $res = Get-Result $r
    Check 'P4 nas-commit-native -DryRun with no -Paths: BLOCKED, exit 2' (($r.ExitCode -eq 2) -and $null -ne $res -and $res.status -eq 'BLOCKED') "exit=$($r.ExitCode) $(Txt $r)"

    [IO.File]::WriteAllText((Join-Path $fx.Nas 'other.txt'), "O`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action nas-commit-native -BackendArgs @('-BranchName', 'master', '-Message', 'native a', '-SkipRebase', '-Paths', 'a.txt', '-IgnoreNoise')
    $res = Get-Result $r
    $files = Up $fx.Upstream @('ls-tree', '--name-only', 'master')
    Check 'P3 nas-commit-native with -Paths: COMPLETED, only a.txt published, other.txt not swept in' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED' -and $files -match 'a\.txt' -and $files -notmatch 'other\.txt') "exit=$($r.ExitCode) $(Txt $r)"
} finally { Remove-OfflineFixture $fx }

# P5 source checks
$src = [IO.File]::ReadAllText($backend)
$code = @([IO.File]::ReadAllLines($backend) | Where-Object { $_ -notmatch '^\s*#' })
Check 'P5 no unscoped git add -A command in code' (@($code | Where-Object { $_ -match 'git add -A(?!\s*--)' -and $_ -match 'Invoke-SSH|-RemoteCmd' }).Count -eq 0)
Check 'P5 no Invoke-PublishCore call with an empty -PathList' (@($code | Where-Object { $_ -match 'Invoke-PublishCore.*-PathList @\(\)' }).Count -eq 0)
$msgLines = @($code | Where-Object { $_ -match '-Action publish -Message' })
Check 'P5 every "-Action publish -Message" success hint names -Paths' (($msgLines.Count -gt 0) -and (@($msgLines | Where-Object { $_ -notmatch '-Paths' }).Count -eq 0)) (($msgLines | Where-Object { $_ -notmatch '-Paths' }) -join ' | ')

# ---------------- N: -IgnoreNoise leaves noise and stash untouched ----------------
function New-NoiseFixture {
    $fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n"; 'noise.txt' = "n0`n" }
    # a pre-existing stash entry (a peer session's), then a fresh tracked-dirty noise file plus an untracked one
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'noise.txt'), "stashed`n", $u8)
    & git -C $fx.Nas -c user.name=x -c user.email=x@example.com stash push -q 2>&1 | Out-Null
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'noise.txt'), "dirty-noise`n", $u8)
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'untracked-noise.txt'), "u`n", $u8)
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'a.txt'), "A`n", $u8)
    return $fx
}
function Snap($fx) { [pscustomobject]@{ Stash = (Up $fx.Nas @('stash', 'list')); Status = (@((Up $fx.Nas @('status', '--porcelain', '--untracked-files=all')) -split "`n" | Where-Object { $_ -notmatch ' a\.txt$' }) -join '|'); Noise = [IO.File]::ReadAllText((Join-Path $fx.Nas 'noise.txt')); Untr = [IO.File]::ReadAllText((Join-Path $fx.Nas 'untracked-noise.txt')) } }

$fx = New-NoiseFixture
try {
    $s0 = Snap $fx
    Check 'N setup: one stash entry and two noise files exist' (($s0.Stash -match 'stash@\{0\}') -and $s0.Noise -eq "dirty-noise`n") $s0.Stash
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'a.txt', '-Message', 'add a', '-IgnoreNoise')
    $res = Get-Result $r; $s1 = Snap $fx
    Check 'N1 -IgnoreNoise (upstream not moved): COMPLETED, exit 0, a.txt on upstream' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED' -and ((Up $fx.Upstream @('ls-tree', '--name-only', 'master')) -match 'a\.txt')) "exit=$($r.ExitCode) $(Txt $r)"
    Check 'N1 noise bytes, noise status and stash list are unchanged' (($s1.Stash -eq $s0.Stash) -and ($s1.Noise -eq $s0.Noise) -and ($s1.Untr -eq $s0.Untr) -and ($s1.Status -eq $s0.Status)) "before=[$($s0.Stash)|$($s0.Status)] after=[$($s1.Stash)|$($s1.Status)]"
    Check 'N1 no autostash and no stash advice in the output' ((Txt $r) -notmatch 'autostash|git stash') (Txt $r)
    $calls = (Get-FixtureStubCalls -Fixture $fx) -join "`n"
    Check 'N1 no ssh command ran --autostash or stash push/pop/apply' ($calls -notmatch 'autostash|git stash (push|pop|apply)')
} finally { Remove-OfflineFixture $fx }

$fx = New-NoiseFixture
try {
    $s0 = Snap $fx
    Peer-Push $fx 'peer.txt' "P`n"
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'a.txt', '-Message', 'add a', '-IgnoreNoise')
    $res = Get-Result $r; $s1 = Snap $fx
    Check 'N2 -IgnoreNoise, upstream moved: noise is never rebased over -> push rejected -> PARTIAL, exit 3' (($r.ExitCode -eq 3) -and $null -ne $res -and $res.status -eq 'PARTIAL') "exit=$($r.ExitCode) $(Txt $r)"
    Check 'N2 noise bytes, noise status and stash list are unchanged' (($s1.Stash -eq $s0.Stash) -and ($s1.Noise -eq $s0.Noise) -and ($s1.Untr -eq $s0.Untr) -and ($s1.Status -eq $s0.Status)) "before=[$($s0.Stash)|$($s0.Status)] after=[$($s1.Stash)|$($s1.Status)]"
    Check 'N2 no autostash and no stash advice in the output' ((Txt $r) -notmatch 'autostash|git stash') (Txt $r)
    $calls = (Get-FixtureStubCalls -Fixture $fx) -join "`n"
    Check 'N2 no ssh command ran --autostash or stash push/pop/apply' ($calls -notmatch 'autostash|git stash (push|pop|apply)')
} finally { Remove-OfflineFixture $fx }

$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" }
try {
    Peer-Push $fx 'peer.txt' "P`n"
    [IO.File]::WriteAllText((Join-Path $fx.Nas 'a.txt'), "A`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'a.txt', '-Message', 'add a')
    $res = Get-Result $r
    $files = Up $fx.Upstream @('ls-tree', '--name-only', 'master')
    Check 'N3 clean tree, upstream moved: plain pull --rebase, COMPLETED, upstream has both a.txt and peer.txt' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED' -and $files -match 'a\.txt' -and $files -match 'peer\.txt') "exit=$($r.ExitCode) $(Txt $r)"
    Check 'N3 the rebase ran without --autostash' (((Txt $r) -match 'git pull --rebase') -and ((Txt $r) -notmatch 'autostash')) (Txt $r)
} finally { Remove-OfflineFixture $fx }

$fx = New-NoiseFixture
try {
    $s0 = Snap $fx
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'a.txt', '-Message', 'add a')
    $res = Get-Result $r; $s1 = Snap $fx
    Check 'N4 refusal without -IgnoreNoise: BLOCKED, exit 2, names the noise paths' (($r.ExitCode -eq 2) -and $null -ne $res -and $res.status -eq 'BLOCKED' -and (Txt $r) -match 'noise\.txt') "exit=$($r.ExitCode) $(Txt $r)"
    Check 'N4 refusal text gives no stash advice' ((Txt $r) -notmatch 'git stash|stash them') (Txt $r)
    Check 'N4 tree and stash list unchanged by the refusal' (($s1.Stash -eq $s0.Stash) -and ($s1.Noise -eq $s0.Noise) -and ($s1.Status -eq $s0.Status))
} finally { Remove-OfflineFixture $fx }

Check 'N5 no --autostash in code lines' (@($code | Where-Object { $_ -match '--autostash' }).Count -eq 0) (($code | Where-Object { $_ -match '--autostash' } | Select-Object -First 3) -join ' | ')
Check 'N5 no git stash push/pop/apply text in code lines' (@($code | Where-Object { $_ -match 'git stash (push|pop|apply)' }).Count -eq 0)

# ---------------- F: .basehash under -Force ----------------
$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" }
try {
    $f1 = Join-Path $fx.Clone 'f1.txt'; [IO.File]::WriteAllText($f1, "force one`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action write -BackendArgs @('-RemotePath', 'f1.txt', '-LocalFile', $f1, '-Force')
    $res = Get-Result $r
    Check 'F1 write -Force succeeds' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED') "exit=$($r.ExitCode) $(Txt $r)"
    Check 'F1 write -Force: .basehash exists and equals the sha256 of the uploaded file' ((Test-Path -LiteralPath "$f1.basehash") -and ((Get-Content -LiteralPath "$f1.basehash" -Raw).Trim() -eq (Sha256 $f1))) "exists=$(Test-Path -LiteralPath "$f1.basehash")"

    $null = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action publish -BackendArgs @('-Paths', 'f1.txt', '-Message', 'f1')
    $f2 = Join-Path $fx.Clone 'f2.txt'; [IO.File]::WriteAllText($f2, "force two`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action write-commit -BackendArgs @('-RemotePath', 'f2.txt', '-LocalFile', $f2, '-Message', 'f2', '-Force')
    $res = Get-Result $r
    Check 'F2 write-commit -Force succeeds' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED') "exit=$($r.ExitCode) $(Txt $r)"
    Check 'F2 write-commit -Force: .basehash equals the sha256 of the uploaded file' ((Test-Path -LiteralPath "$f2.basehash") -and ((Get-Content -LiteralPath "$f2.basehash" -Raw).Trim() -eq (Sha256 $f2)))

    $f3 = Join-Path $fx.Clone 'f3.txt'; [IO.File]::WriteAllText($f3, "force three`n", $u8)
    $h3 = Sha256 $f3   # sync-upload-ahead restores (here: removes) the published local copy afterwards; the sidecar stays
    $map = Join-Path $fx.Clone 'map3.json'
    [IO.File]::WriteAllText($map, ('[{"local":"' + ($f3.Replace([string][char]92, '/')) + '","remote":"f3.txt"}]'), $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action sync-upload-ahead -BackendArgs @('-FileMapFile', $map, '-Message', 'f3', '-Force')
    $res = Get-Result $r
    Check 'F3 sync-upload-ahead -Force succeeds' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED') "exit=$($r.ExitCode) $(Txt $r)"
    Check 'F3 sync-upload-ahead -Force: .basehash equals the sha256 of the uploaded file' ((Test-Path -LiteralPath "$f3.basehash") -and ((Get-Content -LiteralPath "$f3.basehash" -Raw).Trim() -eq $h3))

    $f4 = Join-Path $fx.Clone 'f4.txt'; [IO.File]::WriteAllText($f4, "force four`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action write -BackendArgs @('-RemotePath', 'f4.txt', '-LocalFile', $f4, '-Force', '-BaseCommit', 'not-a-commit')
    Check 'F4 -Force does not waive the -BaseCommit guard: illegal -BaseCommit refused, no sidecar written' (($r.ExitCode -ne 0) -and -not (Test-Path -LiteralPath "$f4.basehash")) "exit=$($r.ExitCode) $(Txt $r)"

    # without -Force the sidecar is still written (unchanged behaviour)
    $f5 = Join-Path $fx.Clone 'f5.txt'; [IO.File]::WriteAllText($f5, "plain five`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action write -BackendArgs @('-RemotePath', 'f5.txt', '-LocalFile', $f5)
    Check 'F5 write without -Force still writes the sidecar' ((Test-Path -LiteralPath "$f5.basehash") -and ((Get-Content -LiteralPath "$f5.basehash" -Raw).Trim() -eq (Sha256 $f5))) "exit=$($r.ExitCode) $(Txt $r)"
} finally { Remove-OfflineFixture $fx }

# ---------------- G: forced upload, then normal upload of the same file (AC25) ----------------
$fx = New-OfflineFixture -SeedFiles @{ 'README.md' = "seed`n" }
try {
    $g = Join-Path $fx.Clone 'g.txt'; $gNas = Join-Path $fx.Nas 'g.txt'
    [IO.File]::WriteAllText($g, "g version one`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action write -BackendArgs @('-RemotePath', 'g.txt', '-LocalFile', $g, '-Force')
    $res = Get-Result $r
    Check 'G1 forced upload of g.txt succeeds and the sidecar matches the uploaded file' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED' -and (Test-Path -LiteralPath "$g.basehash") -and ((Get-Content -LiteralPath "$g.basehash" -Raw).Trim() -eq (Sha256 $g))) "exit=$($r.ExitCode) $(Txt $r)"

    [IO.File]::WriteAllText($g, "g version two`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action write -BackendArgs @('-RemotePath', 'g.txt', '-LocalFile', $g)
    $res = Get-Result $r
    Check 'G2 normal upload of the same file right after the forced one: COMPLETED, exit 0, not refused as stale' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED' -and ((Txt $r) -notmatch 'Refusing|remote changed|no baseline')) "exit=$($r.ExitCode) $(Txt $r)"
    Check 'G2 after the normal upload the sidecar matches the new bytes and the NAS tree holds them' ((Test-Path -LiteralPath "$g.basehash") -and ((Get-Content -LiteralPath "$g.basehash" -Raw).Trim() -eq (Sha256 $g)) -and ((Sha256 $gNas) -eq (Sha256 $g))) "sidecar=$(if (Test-Path -LiteralPath "$g.basehash") { (Get-Content -LiteralPath "$g.basehash" -Raw).Trim() })"

    # forced twice in a row, then a normal upload: the sidecar follows the last forced upload
    [IO.File]::WriteAllText($g, "g version three`n", $u8)
    $null = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action write -BackendArgs @('-RemotePath', 'g.txt', '-LocalFile', $g, '-Force')
    [IO.File]::WriteAllText($g, "g version four`n", $u8)
    $null = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action write -BackendArgs @('-RemotePath', 'g.txt', '-LocalFile', $g, '-Force')
    [IO.File]::WriteAllText($g, "g version five`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action write -BackendArgs @('-RemotePath', 'g.txt', '-LocalFile', $g)
    $res = Get-Result $r
    Check 'G3 two forced uploads then a normal upload: COMPLETED, sidecar matches, NAS tree holds the last bytes' (($r.ExitCode -eq 0) -and $null -ne $res -and $res.status -eq 'COMPLETED' -and ((Get-Content -LiteralPath "$g.basehash" -Raw).Trim() -eq (Sha256 $g)) -and ((Sha256 $gNas) -eq (Sha256 $g))) "exit=$($r.ExitCode) $(Txt $r)"

    # control: a change made on the NAS side after the forced upload is still caught by the normal upload
    [IO.File]::WriteAllText($g, "g version six`n", $u8)
    $null = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action write -BackendArgs @('-RemotePath', 'g.txt', '-LocalFile', $g, '-Force')
    [IO.File]::WriteAllText($gNas, "someone else edited this`n", $u8)
    [IO.File]::WriteAllText($g, "g version seven`n", $u8)
    $r = Invoke-FixtureBackend -Fixture $fx -Backend $backend -Action write -BackendArgs @('-RemotePath', 'g.txt', '-LocalFile', $g)
    Check 'G4 control: a real remote change after the forced upload is still refused as stale' (($r.ExitCode -ne 0) -and ((Txt $r) -match 'remote changed since you last read it') -and ([IO.File]::ReadAllText($gNas) -eq "someone else edited this`n")) "exit=$($r.ExitCode) $(Txt $r)"
} finally { Remove-OfflineFixture $fx }

if ($script:fail -gt 0) { Write-Host "FAILED: $($script:fail)"; exit 1 }
Write-Host 'PASS'; exit 0
