#requires -Version 5.1
# v1.7.1: git-sync-upload-ahead used to decode every committed blob as UTF-8, turn CRLF/CR into LF and append a trailing LF, which
# corrupted PNG and exe files (0x89 became EF BF BD, 0x0D bytes vanished). A blob that holds a NUL byte or is not valid UTF-8 must
# now be uploaded byte for byte; text keeps the old LF normalization. This offline check reads the local working tree only:
# version strings in the wrapper and SKILL.md, the SKILL.md wording, and the binary branch inside Do-GitSyncUploadAhead.
# The behaviour itself is covered by tests/git-sync-upload-ahead.tests.ps1 -Only binary-png-roundtrip-exact / binary-exe-roundtrip-exact.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$src = Join-Path $assetRoot 'script\synology-agent-script.ps1'
$skill = Join-Path $assetRoot 'SKILL.md'
$fail = @()
foreach ($p in @($src, $skill)) { if (-not (Test-Path -LiteralPath $p)) { Write-Host "FAIL: missing $p"; exit 1 } }
$srcText = [IO.File]::ReadAllText($src)
$skillText = [IO.File]::ReadAllText($skill)

if ($srcText -notmatch '(?m)^# synology-agent-script\.ps1\s+v1\.(7\.1|[89]\.\d+|1[0-9]\.\d+)\b') { $fail += 'wrapper header is not v1.7.1 or later' }
if ($srcText -notmatch "version = 'v1\.(7\.1|[89]\.\d+|1[0-9]\.\d+)'") { $fail += "describe does not report version v1.7.1 or later" }
if ($skillText -notmatch '(?m)^version: v1\.(7\.1|[89]\.\d+|1[0-9]\.\d+)\s*$') { $fail += 'SKILL.md frontmatter version is not v1.7.1 or later' }
if ($skillText -notmatch '(?s)binary.{0,200}(byte for byte|unchanged)') { $fail += 'SKILL.md does not say binary blobs are uploaded unchanged' }

$tokens = $null; $errs = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($src, [ref]$tokens, [ref]$errs)
if ($errs -and $errs.Count) { $fail += "parse errors: $($errs[0].Message)" }
else {
    $up = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq 'Do-GitSyncUploadAhead' }, $true)
    if (-not $up) { $fail += 'Do-GitSyncUploadAhead not found' }
    else {
        $body = $up.Body.Extent.Text
        if ($body -notmatch 'UTF8Encoding\]::new\(\$false,\s*\$true\)') { $fail += 'upload loop does not use a strict (throwing) UTF-8 decoder' }
        if ($body -notmatch '\[byte\]0') { $fail += 'upload loop does not look for a NUL byte' }
        if ($body -notmatch 'WriteAllBytes\(\$localTempPath') { $fail += 'upload loop never writes the blob bytes unchanged' }
    }
}
if ($fail.Count) { foreach ($f in $fail) { Write-Host "FAIL: $f" }; Write-Host "FAILED: $($fail.Count)"; exit 1 }
Write-Host 'PASS'
exit 0
