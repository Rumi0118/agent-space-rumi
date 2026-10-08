# segments: compound commands are covered only when every segment is covered (v1.19.0).
. "$PSScriptRoot\_common.ps1"
. "$script:SkillDir\script\lib-analysis.ps1"
$cd  = @('Bash(cd /x*)')
$both = @('Bash(cd /x*)', 'Bash(foo *)')
Assert-True ((Test-CommandCovered -Cmd 'cd /x; foo' -Tool 'Bash' -AllowRules $cd) -eq $false) 'cd rule alone does not cover "cd /x; foo"'
Assert-True ((Test-CommandCovered -Cmd 'cd /x; foo a' -Tool 'Bash' -AllowRules $both) -eq $true) 'both segments covered -> covered'
Assert-True ((Test-CommandCovered -Cmd 'cd /x && foo a || foo b' -Tool 'Bash' -AllowRules $both) -eq $true) '&& and || split'
Assert-True ((Test-CommandCovered -Cmd 'foo a | bar' -Tool 'Bash' -AllowRules @('Bash(foo *)')) -eq $false) 'pipe tail uncovered -> not covered'
Assert-True ((Test-CommandCovered -Cmd "ssh h 'cd /y; rm z'" -Tool 'Bash' -AllowRules @('Bash(ssh *)')) -eq $true) 'separator inside quotes does not split'
Assert-True ((Test-CommandCovered -Cmd 'foo a 2>&1' -Tool 'Bash' -AllowRules @('Bash(foo *)')) -eq $true) '2>&1 is not a separator'
Assert-True ((Test-CommandCovered -Cmd "foo - <<'EOF'`nline1; x`nline2`nEOF" -Tool 'Bash' -AllowRules @('Bash(foo *)')) -eq $true) 'heredoc body is not split'
Assert-True ((Test-CommandCovered -Cmd 'foo a' -Tool 'Bash' -AllowRules @('Bash(foo *)')) -eq $true) 'single segment unchanged'
Assert-True ((Test-CommandCovered -Cmd 'zzz' -Tool 'Bash' -AllowRules @()) -eq $false) 'no rules -> not covered'
Assert-True ((Test-CommandCovered -Cmd "foo 'unterminated; bar" -Tool 'Bash' -AllowRules @('Bash(foo *)')) -eq $true) 'unterminated quote does not throw or split'
$segs = @(Split-CommandSegments -Cmd 'a; b && c | d')
Assert-True ($segs.Count -eq 4) 'Split-CommandSegments returns 4 segments'
Exit-Result
