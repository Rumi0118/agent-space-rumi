# Shared helpers for tests/self. Pure ASCII.
$script:SkillDir = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$script:Fail = 0
function Assert-True {
    param([bool]$Cond, [string]$Msg)
    if ($Cond) { Write-Output "  PASS: $Msg" } else { Write-Output "  FAIL: $Msg"; $script:Fail++ }
}
function New-TempDir {
    $d = Join-Path ([System.IO.Path]::GetTempPath()) ("pltest-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Force $d | Out-Null
    return $d
}
function Write-Fixture {
    param([string]$Path, [string]$Text)
    $dir = Split-Path $Path -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
    [System.IO.File]::WriteAllText($Path, $Text, [System.Text.UTF8Encoding]::new($false))
}
function Write-SettingsFixture {
    param([string]$Path, [string[]]$Rules)
    $obj = [ordered]@{ permissions = [ordered]@{ allow = @($Rules) } }
    Write-Fixture -Path $Path -Text ($obj | ConvertTo-Json -Depth 5)
}
function Exit-Result {
    if ($script:Fail -gt 0) { Write-Output "RESULT: FAIL ($script:Fail)"; exit 1 }
    Write-Output "RESULT: PASS"; exit 0
}
