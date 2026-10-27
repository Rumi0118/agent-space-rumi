# local-path-normalizer.tests.ps1
# Mode: Offline
# SPEC-8.7  path forms incl. non-ASCII (CJK) names
# Unit tests for Resolve-LocalPath (local-path-normalizer.ps1): turns Git Bash style drive paths
# (/c/x, /cygdrive/c/x) into Windows paths; everything else is returned unchanged.
# Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
$modPath = Join-Path $root 'local-path-normalizer.ps1'
$failures = @()
if (-not (Test-Path -LiteralPath $modPath)) {
    Write-Host "FAIL: local-path-normalizer.ps1 missing: $modPath"; exit 1
}
. $modPath

function Expect($name, $in, $want) {
    try { $got = Resolve-LocalPath $in } catch { $script:failures += "$name : threw '$($_.Exception.Message)'"; return }
    if ($got -ne $want) { $script:failures += "$name : '$in' -> '$got', want '$want'" }
}

$D = 'C:'   # drive built here so no machine-specific user path literal sits in the file
Expect 'basic'          '/c/Users/x/a.md'            "$D\Users\x\a.md"
Expect 'upper'          '/C/x'                       'C:\x'
Expect 'cygdrive'       '/cygdrive/d/x/y'            'D:\x\y'
Expect 'drive-only'     '/c'                         'C:\'
Expect 'drive-slash'    '/c/'                        'C:\'
Expect 'cygdrive-only'  '/cygdrive/c'                'C:\'
Expect 'spaces-cjk'     '/c/Users/測試 dir/a b.md'   "$D\Users\測試 dir\a b.md"
# unchanged
Expect 'multi-letter'   '/cygdrive/cc/x'             '/cygdrive/cc/x'
Expect 'home'           '/home/x'                    '/home/x'
Expect 'tmp'            '/tmp/x'                     '/tmp/x'
Expect 'win-back'       'C:\x\y'                     'C:\x\y'
Expect 'win-fwd'        'C:/x/y'                     'C:/x/y'
Expect 'relative'       'a/b.md'                     'a/b.md'
Expect 'dot-rel'        './c/x'                      './c/x'
Expect 'unc'            '//server/share/x'           '//server/share/x'
Expect 'unc-back'       '\server\share\x'           '\server\share\x'
Expect 'colon-form'     '/c:/x'                      '/c:/x'
Expect 'tilde'          '~/x'                        '~/x'
Expect 'trailing-nl'    "/c/x`n"                    "/c/x`n"
Expect 'empty'          ''                           ''

if ($failures.Count -gt 0) { $failures | ForEach-Object { Write-Host "FAIL: $_" }; exit 1 }
Write-Host 'PASS'; exit 0
