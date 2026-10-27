# remote-root-normalizer.tests.ps1
# Mode: Offline
# SPEC-8.7  remote root forms, fail-closed values
# Unit tests for Resolve-RemoteRoot (remote-root-normalizer.ps1): restores a -RemoteRoot that
# Git Bash (MSYS) rewrote into a Windows path, and fails closed on values it cannot restore.
# Exit: 0 pass, 1 fail
$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
$modPath = Join-Path $root 'remote-root-normalizer.ps1'
$failures = @()
if (-not (Test-Path -LiteralPath $modPath)) {
    Write-Host "FAIL: remote-root-normalizer.ps1 missing: $modPath"; exit 1
}
. $modPath

function Expect-Value($name, $in, $want) {
    try { $got = Resolve-RemoteRoot $in } catch { $script:failures += "$name : threw '$($_.Exception.Message)'"; return }
    if ($got -ne $want) { $script:failures += "$name : '$in' -> '$got', want '$want'" }
}
function Expect-Throw($name, $in, $pattern) {
    try { $got = Resolve-RemoteRoot $in; $script:failures += "$name : '$in' returned '$got', expected throw" }
    catch { if ($_.Exception.Message -notmatch $pattern) { $script:failures += "$name : threw '$($_.Exception.Message)', want /$pattern/" } }
}

# AC-1 restore
Expect-Value 'plain'            '/home/jenkins/x'                                   '/home/jenkins/x'
Expect-Value 'double-slash'     '//home/jenkins/x'                                  '/home/jenkins/x'
Expect-Value 'triple-slash'     '///home/jenkins/x'                                 '/home/jenkins/x'
Expect-Value 'trailing-slash'   '/home/jenkins/x/'                                  '/home/jenkins/x'
Expect-Value 'gitbash-fwd'      'C:/Program Files/Git/home/jenkins/x'               '/home/jenkins/x'
Expect-Value 'gitbash-back'     'C:\Program Files\Git\home\jenkins\x'               '/home/jenkins/x'
Expect-Value 'gitbash-x86'      'C:/Program Files (x86)/Git/home/jenkins/x'         '/home/jenkins/x'
Expect-Value 'git-bare'         'D:/Git/opt/a'                                      '/opt/a'
Expect-Value 'msys64'           'C:/msys64/var/lib/x'                               '/var/lib/x'
Expect-Value 'cygwin64-case'    'c:/CYGWIN64/etc/x'                                 '/etc/x'
Expect-Value 'usr'              'C:/Program Files/Git/usr/local/x'                  '/usr/local/x'
# AC-2 fail-closed
Expect-Throw 'tmp-mangled'      'C:/Users/Synology/AppData/Local/Temp/sgb'          '//tmp|MSYS2_ARG_CONV_EXCL'
Expect-Throw 'other-drive'      'C:/Windows/System32'                               'RemoteRoot'
Expect-Throw 'relative'         'home/jenkins/x'                                    'RemoteRoot'
Expect-Throw 'backslash-lead'   '\home\jenkins\x'                                   'RemoteRoot'
Expect-Throw 'unc'              '\\server\share\x'                                  'RemoteRoot'
Expect-Throw 'tilde'            '~/x'                                               'RemoteRoot'
Expect-Throw 'bare-root'        '/'                                                 'RemoteRoot'
Expect-Throw 'bare-root-dbl'    '//'                                                'RemoteRoot'
Expect-Throw 'msys-prefix-only' 'C:/Program Files/Git'                              'RemoteRoot'

if ($failures.Count -gt 0) { $failures | ForEach-Object { Write-Host "FAIL: $_" }; exit 1 }
Write-Host 'PASS'; exit 0
