# Pack the four NAS repos to tar.gz and overwrite them on the share. Any failure -> exit 1.
# Keep this file ASCII-only: Windows PowerShell 5.1 misreads UTF-8 without BOM.
$dest = '\\10.17.173.1\File Storage - Rumi\temp'
$key  = "$env:USERPROFILE\.ssh\id_ed25519"
$fail = 0
$dest2 = '\\rumihome.synology.me\download\claude-skills'
foreach ($r in 'agent-framework','agent-knowledge','agent-space-rumi','agent-workspace') {
    $out = "$dest\$r.tar.gz"
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = 'ssh'
    $psi.Arguments = "-i `"$key`" -p 23231 -o BatchMode=yes root@rumi725p.synology.me `"tar czf - -C /home/jenkins $r`""
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.RedirectStandardInput = $true
    $psi.UseShellExecute = $false
    $p = [System.Diagnostics.Process]::Start($psi)
    $p.StandardInput.Close()
    $errTask = $p.StandardError.ReadToEndAsync()
    $fs = $null
    try {
        $fs = [System.IO.File]::Create($out)
        $p.StandardOutput.BaseStream.CopyTo($fs)
    } catch { "write error: $($_.Exception.Message)" } finally { if ($fs) { $fs.Close() } }
    $p.WaitForExit()
    $size = if (Test-Path -LiteralPath $out) { (Get-Item -LiteralPath $out).Length } else { 0 }
    if ($p.ExitCode -ne 0 -or $size -eq 0) {
        Write-Output "FAIL: $r (exit $($p.ExitCode)) $($errTask.Result)"; $fail = 1
    } else {
        Write-Output ("OK: {0} ({1:N0} bytes)" -f $r, $size)
        if ($r -in 'agent-framework','agent-space-rumi') {
            try {
                Copy-Item -LiteralPath $out -Destination "$dest2\$r.tar.gz" -ErrorAction Stop
                Write-Output "OK: $r copy -> $dest2"
            } catch {
                Write-Output "FAIL: $r copy -> $dest2 ($($_.Exception.Message))"; $fail = 1
            }
        }
    }
}
exit $fail
