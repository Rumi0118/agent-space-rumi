# add-rule: works when user-wide settings.json has no permissions/allow yet.
. "$PSScriptRoot\_common.ps1"
$td = New-TempDir
try {
    $home2 = Join-Path $td 'home'
    $set   = Join-Path $home2 '.claude\settings.json'
    Write-Fixture -Path $set -Text '{ "hooks": {} }'
    $clean = "$script:SkillDir\script\permission-lifecycle-clean.ps1"
    $old = $env:USERPROFILE
    $env:USERPROFILE = $home2
    try {
        $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $clean -Action add-rule -Rule 'Bash(mytool *)' 2>&1 | Out-String
        $out2 = & powershell -NoProfile -ExecutionPolicy Bypass -File $clean -Action add-rule -Rule 'Bash(mytool *)' 2>&1 | Out-String
    } finally { $env:USERPROFILE = $old }
    $s = Get-Content $set -Raw -Encoding UTF8 | ConvertFrom-Json
    Assert-True ($out -match 'Added:') 'add-rule succeeds on settings.json without permissions'
    Assert-True (@($s.permissions.allow) -contains 'Bash(mytool *)') 'rule written to permissions.allow'
    Assert-True ($null -ne $s.hooks) 'existing keys preserved'
    Assert-True ($out2 -match 'already present') 'second add is idempotent'
} finally { Remove-Item $td -Recurse -ErrorAction SilentlyContinue }
Exit-Result
