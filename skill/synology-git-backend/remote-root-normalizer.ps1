# remote-root-normalizer.ps1
# Pure helper dot-sourced by synology-git-backend.ps1 (same pattern as nas-rev-sync-parser.ps1) so it
# stays unit-testable without SSH (see tests/remote-root-normalizer.tests.ps1).
#
# Git Bash (MSYS) rewrites a native-command argument that looks like a POSIX absolute path, so
# `-RemoteRoot /home/jenkins/x` reaches PowerShell as `C:/Program Files/Git/home/jenkins/x`.
# Resolve-RemoteRoot undoes that rewrite for the known MSYS install prefixes and fails closed on
# anything else (before any SSH call), so a wrong path is never sent to the NAS.
function Resolve-RemoteRoot {
    param([string]$Value)

    $fix = "Pass it with a leading '//' (e.g. //home/jenkins/repo), or set MSYS2_ARG_CONV_EXCL='*' in Git Bash, or run from PowerShell."
    $v = $Value

    # '//home/x' (MSYS leaves it alone) -> '/home/x'
    if ($v -match '^/+') { $v = '/' + $v.TrimStart('/') }

    if ($v -notmatch '^/') {
        if ($v -match '^[A-Za-z]:[\\/]') {
            $p = $v.Replace('\', '/')
            if ($p -match '(?i)^[A-Za-z]:/(?:Program Files(?: \(x86\))?/Git|Git|msys64|msys2|cygwin64|cygwin)(/.*)$') {
                $v = $Matches[1]
            } elseif ($p -match '(?i)/AppData/Local/Temp(/|$)') {
                throw "-RemoteRoot '$Value' looks like Git Bash rewrote '/tmp/...' into the Windows Temp dir, which cannot be restored. $fix (for /tmp: //tmp/...)"
            } else {
                throw "-RemoteRoot '$Value' is a Windows drive path that is not a known MSYS rewrite of a POSIX path, so it was not sent. $fix"
            }
        } else {
            throw "-RemoteRoot '$Value' must be an absolute POSIX path on the NAS (starting with '/'). $fix"
        }
    }

    $v = $v.TrimEnd('/')
    if ($v -eq '') { throw "-RemoteRoot '$Value' resolves to '/', which is not a valid repo root." }
    return $v
}
