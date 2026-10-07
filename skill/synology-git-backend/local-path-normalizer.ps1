# local-path-normalizer.ps1
# Pure helper dot-sourced by synology-git-backend.ps1 (same pattern as remote-root-normalizer.ps1) so it
# stays unit-testable without SSH (see tests/local-path-normalizer.tests.ps1).
#
# With MSYS2_ARG_CONV_EXCL='*' (or a caller that skips conversion) Git Bash hands local path parameters
# such as -LocalFile through as '/c/Users/x/a.md', which native Windows PowerShell reads as a path on
# the current drive. Resolve-LocalPath turns the Git Bash drive forms ('/c/...', '/cygdrive/c/...')
# into 'C:\...'. A single-letter first segment is always treated as a drive (ruled 2026-10-07; this
# script only runs on Windows). Anything else is returned unchanged.
function Resolve-LocalPath {
    param([string]$Value)

    if ([string]::IsNullOrEmpty($Value)) { return $Value }
    if ($Value -match '^(?:/cygdrive)?/([A-Za-z])(?:/(.*))?\z') {
        $out = $Matches[1].ToUpper() + ':\' + ([string]$Matches[2]).Replace('/', '\')
        [Console]::Error.WriteLine("[local-path] converted '$Value' -> '$out'")
        return $out
    }
    return $Value
}
