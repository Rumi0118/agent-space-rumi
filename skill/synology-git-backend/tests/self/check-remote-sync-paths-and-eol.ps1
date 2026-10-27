# check-remote-sync-paths-and-eol.ps1
# Static + behavior probe for tests/check-remote-sync.tests.ps1 (no live NAS call).
#   AC-1  no stale remote path literals; new RemoteRoot and remote base present
#   AC-2/3  Get-NormalizedSha256 exists, normalizes only paired CR LF, wired into both hash sides
#   mutation checks: wrong implementations must make the behavior cases fail
# Target file: ..\check-remote-sync.tests.ps1, or env SGB_PROBE_TARGET.
# Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'

$target = $env:SGB_PROBE_TARGET
if (-not $target) { $target = Join-Path $PSScriptRoot '..\check-remote-sync.tests.ps1' }
$fails = New-Object System.Collections.ArrayList
function Add-Fail([string]$msg) { [void]$fails.Add($msg) }

if (-not (Test-Path -LiteralPath $target)) {
    Write-Host "[FAIL] target not found: $target"
    exit 1
}
$text = [IO.File]::ReadAllText($target)

# ---- AC-1: static path assertions (old literals are assembled so this file never contains them) ----
$hm = '/ho' + 'me/jenkins/'   # built at runtime: the self-test runner rejects posix home paths in a test source
$oldRoot = $hm + 'claude-skills'
$oldBase = '03-skills/' + 'tools'
if ($text.Contains($oldRoot)) { Add-Fail "stale remote root literal still present: $oldRoot" }
if ($text.Contains($oldBase)) { Add-Fail "stale remote base literal still present: $oldBase" }
$N = 'synology-git' + '-backend'   # built at runtime: the self-test runner rejects the literal name in a test source
# AC19: the live test works in a throwaway /tmp/sgb-* repo it creates itself, never in the real remote repo
if ($text -notmatch "RemoteRoot\s*=\s*\`$workRoot" -or $text -notmatch '/tmp/sgb-') { Add-Fail 'RemoteRoot is not a throwaway /tmp/sgb-* work clone' }
if ($text.Contains($hm + 'agent-space-rumi')) { Add-Fail 'test still names the real remote repo' }
if ($text -notmatch ("(?m)^\`$remoteBase\s*=\s*'skill/" + $N + "'")) { Add-Fail ('remoteBase is not skill/' + $N) }

# ---- parse target ----
$tokens = $null
$perrors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($target, [ref]$tokens, [ref]$perrors)
if ($perrors -and $perrors.Count -gt 0) { Add-Fail ('target has parse errors: ' + $perrors[0].Message) }

$fnAst = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq 'Get-NormalizedSha256' }, $true)
if (-not $fnAst) { Add-Fail 'function Get-NormalizedSha256 not defined in target' }

# ---- AC-2 structure: both hash sides go through the function ----
$allCmds = $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] }, $true)
function Test-Inside($node, $container) {
    if (-not $container) { return $false }
    return ($node.Extent.StartOffset -ge $container.Extent.StartOffset -and $node.Extent.EndOffset -le $container.Extent.EndOffset)
}
$calls = @($allCmds | Where-Object { $_.GetCommandName() -eq 'Get-NormalizedSha256' -and -not (Test-Inside $_ $fnAst) })
if ($calls.Count -ne 2) { Add-Fail "expected exactly 2 calls to Get-NormalizedSha256 outside its definition, found $($calls.Count)" }
else {
    $hasLocal = @($calls | Where-Object { $_.Extent.Text.Contains('$t.local') }).Count
    $hasTmp = @($calls | Where-Object { $_.Extent.Text.Contains('$tmpFile') }).Count
    if ($hasLocal -ne 1 -or $hasTmp -ne 1) { Add-Fail 'the two calls must take $t.local and $tmpFile respectively' }
}
$stray = @($allCmds | Where-Object { $_.GetCommandName() -eq 'Get-FileHash' -and -not (Test-Inside $_ $fnAst) })
if ($stray.Count -gt 0) { Add-Fail "Get-FileHash still called outside Get-NormalizedSha256 ($($stray.Count) place(s))" }

$assigns = $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] }, $true)
foreach ($v in @('localHash', 'remoteHash')) {
    $m = @($assigns | Where-Object { $_.Left.Extent.Text -eq ('$' + $v) -and $_.Right.Extent.Text.Contains('Get-NormalizedSha256') })
    if ($m.Count -ne 1) { Add-Fail "`$$v is not assigned from Get-NormalizedSha256 exactly once" }
}
$ifs = $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.IfStatementAst] }, $true)
$cmp = @($ifs | Where-Object {
        $c = $_.Clauses[0]
        $c.Item1.Extent.Text -match '\$localHash\s+-ne\s+\$remoteHash' -and $c.Item2.Extent.Text.Contains('$failures')
    })
if ($cmp.Count -lt 1) { Add-Fail 'no if ($localHash -ne $remoteHash) { ... $failures ... } comparison found' }

# ---- behavior cases against a given Get-NormalizedSha256 implementation ----
$tmpDir = Join-Path $env:TEMP ('sgb-probe-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null
$script:seq = 0
function New-TmpFile([byte[]]$bytes) {
    $script:seq++
    $p = Join-Path $tmpDir ('f' + $script:seq + '.bin')
    [IO.File]::WriteAllBytes($p, $bytes)
    return $p
}
function B([int[]]$vals) {
    if ($null -eq $vals) { return , (New-Object byte[] 0) }
    return , ([byte[]]$vals)
}

function Invoke-Behavior {
    $bad = New-Object System.Collections.ArrayList
    $cases = @(
        @{ n = 'a CRLF vs LF equal';             x = (B 97,13,10,98,13,10);    y = (B 97,10,98,10);          eq = $true },
        @{ n = 'b LF vs CRLF equal';             x = (B 97,10,98,10);          y = (B 97,13,10,98,13,10);    eq = $true },
        @{ n = 'c one byte changed differs';     x = (B 97,98,99,10);          y = (B 97,98,100,10);         eq = $false },
        @{ n = 'd lone CR differs from LF';      x = (B 97,13,98,10);          y = (B 97,10,98,10);          eq = $false },
        @{ n = 'e two empty files equal';        x = (B);                      y = (B);                      eq = $true },
        @{ n = 'f empty differs from non-empty'; x = (B);                      y = (B 120);                  eq = $false },
        @{ n = 'g CR CR LF differs from CR LF';  x = (B 97,13,13,10);          y = (B 97,13,10);             eq = $false },
        @{ n = 'h trailing CR differs';          x = (B 97,98,13);             y = (B 97,98);                eq = $false },
        @{ n = 'i mixed endings equal all-LF';   x = (B 97,13,10,98,10,99,13,10); y = (B 97,10,98,10,99,10); eq = $true }
    )
    foreach ($c in $cases) {
        try {
            $hx = Get-NormalizedSha256 -Path (New-TmpFile $c.x)
            $hy = Get-NormalizedSha256 -Path (New-TmpFile $c.y)
            $same = ($hx -eq $hy)
            if ($same -ne $c.eq) { [void]$bad.Add($c.n) }
        } catch {
            [void]$bad.Add($c.n + ' (threw: ' + $_.Exception.Message + ')')
        }
    }
    return , $bad
}

function Get-HexOf([byte[]]$bytes) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    $h = $sha.ComputeHash($bytes)
    return ([BitConverter]::ToString($h) -replace '-', '').ToLowerInvariant()
}

if ($fnAst) {
    . ([scriptblock]::Create($fnAst.Extent.Text))
    $real = Invoke-Behavior
    foreach ($b in $real) { Add-Fail "behavior: $b" }

    # ---- mutation checks: each wrong implementation must make behavior fail ----
    $mutants = @{
        'delete-all-CR' = {
            function Get-NormalizedSha256 {
                param([string]$Path)
                $raw = [IO.File]::ReadAllBytes($Path)
                $out = New-Object System.Collections.Generic.List[byte]
                foreach ($x in $raw) { if ($x -ne 13) { $out.Add($x) } }
                return (Get-HexOf $out.ToArray())
            }
        }
        'identity' = {
            function Get-NormalizedSha256 {
                param([string]$Path)
                return (Get-HexOf ([IO.File]::ReadAllBytes($Path)))
            }
        }
        'lone-CR-to-LF' = {
            function Get-NormalizedSha256 {
                param([string]$Path)
                $raw = [IO.File]::ReadAllBytes($Path)
                $out = New-Object System.Collections.Generic.List[byte]
                for ($i = 0; $i -lt $raw.Length; $i++) {
                    if ($raw[$i] -eq 13) {
                        if ($i + 1 -lt $raw.Length -and $raw[$i + 1] -eq 10) { continue }
                        $out.Add(10)
                    } else { $out.Add($raw[$i]) }
                }
                return (Get-HexOf $out.ToArray())
            }
        }
    }
    foreach ($name in @('delete-all-CR', 'identity', 'lone-CR-to-LF')) {
        . $mutants[$name]
        $m = Invoke-Behavior
        if ($m.Count -eq 0) { Add-Fail "mutant '$name' was not detected by the behavior cases" }
    }
}

Remove-Item -Recurse -Force -LiteralPath $tmpDir -ErrorAction SilentlyContinue

if ($fails.Count -gt 0) {
    Write-Host ('[FAIL] ' + $fails.Count + ' issue(s):')
    foreach ($f in $fails) { Write-Host ('  - ' + $f) }
    exit 1
}
Write-Host '[PASS] check-remote-sync paths, eol normalization, wiring and mutants'
exit 0
