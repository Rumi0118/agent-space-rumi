# hook-version-check.tests.ps1
# Mode: Offline
# SPEC-8.6  PreToolUse permission hook behaviour (stub mode, no SSH)
# Verify PreToolUse version-check hook behavior across three scenarios.
# The hook itself lives at hooks/hook-pretooluse-version-check.ps1.
# Uses stub mode via env SGB_VERSION_CHECK_STUB to avoid SSH.
#
# Exit code:
#   0  all scenarios pass
#   1  any scenario failed

$ErrorActionPreference = 'Stop'
$scriptDir = $PSScriptRoot
$hookPath  = Join-Path $scriptDir '..\hooks\hook-pretooluse-version-check.ps1'
$fixDir    = Join-Path $scriptDir 'fixtures'

if (-not (Test-Path $hookPath)) {
    Write-Host "[FAIL] hook script missing: $hookPath"
    exit 1
}

if (-not (Test-Path $fixDir)) {
    New-Item -ItemType Directory -Path $fixDir -Force | Out-Null
}

function Get-Sha256([string]$path) {
    (Get-FileHash -Algorithm SHA256 -Path $path).Hash.ToLowerInvariant()
}

function Invoke-Hook {
    param(
        [string]$ToolName,
        [string]$FilePath,
        [string]$StubHead,
        [string]$StubLastKnownHead
    )
    $payload = @{
        tool_name = $ToolName
        tool_input = @{ file_path = $FilePath }
    } | ConvertTo-Json -Compress

    $stubFile = Join-Path $fixDir '_stub-head.txt'
    Set-Content -Path $stubFile -Value $StubHead -Encoding ASCII -NoNewline

    $cacheFile = Join-Path $fixDir '_stub-cache.json'
    @{ lastKnownHead = $StubLastKnownHead } | ConvertTo-Json | Set-Content -Path $cacheFile -Encoding ASCII

    $env:SGB_VERSION_CHECK_STUB_HEAD  = $stubFile
    $env:SGB_VERSION_CHECK_STUB_CACHE = $cacheFile

    $tmpOut = New-TemporaryFile
    $payload | & powershell -NoProfile -ExecutionPolicy Bypass -File $hookPath > $tmpOut 2>&1
    $exit = $LASTEXITCODE
    $out = Get-Content -Raw -Path $tmpOut
    Remove-Item $tmpOut -Force

    Remove-Item Env:SGB_VERSION_CHECK_STUB_HEAD  -ErrorAction SilentlyContinue
    Remove-Item Env:SGB_VERSION_CHECK_STUB_CACHE -ErrorAction SilentlyContinue

    return @{ ExitCode = $exit; Output = $out }
}

$failures = @()

# --- Scenario setup: create a fixture file + its sidecar ---
$fixFile     = Join-Path $fixDir 'target.md'
$fixSidecar  = "$fixFile.basehash"
Set-Content -Path $fixFile -Value 'baseline content' -Encoding ASCII -NoNewline
$fixSha = Get-Sha256 $fixFile
Set-Content -Path $fixSidecar -Value "sha256=$fixSha" -Encoding ASCII -NoNewline

# --- Scenario 1: no sidecar drift, HEAD unchanged → ALLOW (exit 0) ---
$r1 = Invoke-Hook -ToolName 'Edit' -FilePath $fixFile `
    -StubHead 'aaaa1111' -StubLastKnownHead 'aaaa1111'
if ($r1.ExitCode -ne 0) {
    $failures += "S1 (HEAD unchanged, no local edits): expected exit 0, got $($r1.ExitCode). Output: $($r1.Output)"
}

# --- Scenario 2: sidecar sha == local sha, remote HEAD moved → DENY (exit 2) ---
$r2 = Invoke-Hook -ToolName 'Edit' -FilePath $fixFile `
    -StubHead 'bbbb2222' -StubLastKnownHead 'aaaa1111'
if ($r2.ExitCode -ne 2) {
    $failures += "S2 (remote ahead, no local edits): expected exit 2, got $($r2.ExitCode). Output: $($r2.Output)"
}
if ($r2.Output -notmatch 'remote ahead' -and $r2.Output -notmatch 'permissionDecision.*deny') {
    $failures += "S2 output should mention 'remote ahead' or 'deny'. Got: $($r2.Output)"
}

# --- Scenario 3: sidecar sha != local sha (local edits in progress), even if HEAD moved → ALLOW ---
Set-Content -Path $fixFile -Value 'user local edit' -Encoding ASCII -NoNewline
$r3 = Invoke-Hook -ToolName 'Write' -FilePath $fixFile `
    -StubHead 'bbbb2222' -StubLastKnownHead 'aaaa1111'
if ($r3.ExitCode -ne 0) {
    $failures += "S3 (local edits in progress, HEAD moved): expected exit 0 (don't interrupt user's edit), got $($r3.ExitCode). Output: $($r3.Output)"
}

# Reset for scenario 4
Set-Content -Path $fixFile -Value 'baseline content' -Encoding ASCII -NoNewline

# --- Scenario 4: file without sidecar → ALLOW (path not governed) ---
$fixFileUngoverned = Join-Path $fixDir 'ungoverned.md'
Set-Content -Path $fixFileUngoverned -Value 'random file' -Encoding ASCII -NoNewline
$r4 = Invoke-Hook -ToolName 'Edit' -FilePath $fixFileUngoverned `
    -StubHead 'bbbb2222' -StubLastKnownHead 'aaaa1111'
if ($r4.ExitCode -ne 0) {
    $failures += "S4 (no sidecar): expected exit 0, got $($r4.ExitCode). Output: $($r4.Output)"
}

# --- Scenario 5: non-governed tool (Bash) → ALLOW (hook only guards Edit/Write/MultiEdit/NotebookEdit) ---
$r5 = Invoke-Hook -ToolName 'Bash' -FilePath $fixFile `
    -StubHead 'bbbb2222' -StubLastKnownHead 'aaaa1111'
if ($r5.ExitCode -ne 0) {
    $failures += "S5 (Bash tool, hook out of scope): expected exit 0, got $($r5.ExitCode). Output: $($r5.Output)"
}

# --- Cleanup ---
Remove-Item -Force $fixFile, $fixSidecar, $fixFileUngoverned -ErrorAction SilentlyContinue
Remove-Item -Force (Join-Path $fixDir '_stub-head.txt') -ErrorAction SilentlyContinue
Remove-Item -Force (Join-Path $fixDir '_stub-cache.json') -ErrorAction SilentlyContinue

if ($failures.Count -gt 0) {
    Write-Host "[FAIL] $($failures.Count) scenario(s) failed:"
    $failures | ForEach-Object { Write-Host "  - $_" }
    exit 1
}

Write-Host "[PASS] all 5 scenarios pass"
exit 0
