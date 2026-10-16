# lib-autoallow.ps1
# =============================================================================
# Auto-allow decision for Bash commands whose structure Claude Code cannot check
# before running ($(...), backticks, $var, loops). Dot-sourced by
# hooks/hook-pretooluse-block.ps1 together with lib-analysis.ps1.
# DEFINES FUNCTIONS ONLY (no side effects on load).
#
# Idea: split the command into its simple commands, descending into $(...),
# backticks and <(...) / >(...); allow only if EVERY simple command is covered
# by an allow rule, has a literal command name, and nothing hits a deny/ask rule
# or a hard-deny pattern. Any doubt -> no decision (Claude Code prompts as usual).
# =============================================================================

$script:AA_MAX_DEPTH = 6

# Index of the ')' closing the '(' at $Open (quote-aware); -1 when unbalanced.
function Find-AACloseParen {
    param([string]$S, [int]$Open)
    $depth = 0
    $n = $S.Length
    for ($i = $Open; $i -lt $n; $i++) {
        $c = $S[$i]
        if ($c -eq '\') { $i++; continue }
        if ($c -eq "'") { $j = $S.IndexOf("'", $i + 1); if ($j -lt 0) { return -1 }; $i = $j; continue }
        if ($c -eq '"') {
            $i++
            while ($i -lt $n -and $S[$i] -ne '"') {
                if ($S[$i] -eq '\') { $i++ }
                elseif ($S[$i] -eq '$' -and ($i + 1) -lt $n -and $S[$i + 1] -eq '(') {
                    $k = Find-AACloseParen -S $S -Open ($i + 1)
                    if ($k -lt 0) { return -1 }
                    $i = $k
                }
                $i++
            }
            continue
        }
        if ($c -eq '(') { $depth++ }
        elseif ($c -eq ')') { $depth--; if ($depth -eq 0) { return $i } }
    }
    return -1
}

# Flat list of simple-command texts of $Text, including those nested in
# $(...), backticks, <(...), >(...). Returns $null when it cannot be parsed
# with confidence (unbalanced, heredoc, too deep).
function Get-AASimpleCommands {
    param([string]$Text, [int]$Depth = 0)
    if ($Depth -gt $script:AA_MAX_DEPTH) { return $null }
    $out = New-Object System.Collections.ArrayList
    $cur = New-Object System.Text.StringBuilder
    $n = $Text.Length
    $inDq = $false
    for ($i = 0; $i -lt $n; $i++) {
        $c = $Text[$i]
        $nx = if (($i + 1) -lt $n) { $Text[$i + 1] } else { [char]0 }
        if ($c -eq '\') {
            [void]$cur.Append($c)
            if (($i + 1) -lt $n) { [void]$cur.Append($Text[$i + 1]); $i++ }
            continue
        }
        if (-not $inDq -and $c -eq "'") {
            $ansi = ($i -gt 0 -and $Text[$i - 1] -eq '$')
            $j = $i + 1
            while ($j -lt $n) {
                if ($ansi -and $Text[$j] -eq '\') { $j += 2; continue }
                if ($Text[$j] -eq "'") { break }
                $j++
            }
            if ($j -ge $n) { return $null }
            [void]$cur.Append($Text.Substring($i, $j - $i + 1))
            $i = $j
            continue
        }
        if ($c -eq '"') { $inDq = -not $inDq; [void]$cur.Append($c); continue }
        if ($c -eq '<' -and $nx -eq '<' -and -not $inDq) { return $null }  # heredoc: not judged
        # arithmetic $(( ... )) is text, not a command
        if ($c -eq '$' -and $nx -eq '(' -and ($i + 2) -lt $n -and $Text[$i + 2] -eq '(') {
            $k = Find-AACloseParen -S $Text -Open ($i + 1)
            if ($k -lt 0) { return $null }
            $inner = $Text.Substring($i + 1, $k - $i)
            if ($inner -match '\$\(|`') { return $null }
            [void]$cur.Append($Text.Substring($i, $k - $i + 1))
            $i = $k
            continue
        }
        $isSub = ($c -eq '$' -and $nx -eq '(') -or (-not $inDq -and ($c -eq '<' -or $c -eq '>') -and $nx -eq '(')
        if ($isSub) {
            $k = Find-AACloseParen -S $Text -Open ($i + 1)
            if ($k -lt 0) { return $null }
            $sub = Get-AASimpleCommands -Text $Text.Substring($i + 2, $k - $i - 2) -Depth ($Depth + 1)
            if ($null -eq $sub) { return $null }
            foreach ($s in $sub) { [void]$out.Add($s) }
            [void]$cur.Append($Text.Substring($i, $k - $i + 1))
            $i = $k
            continue
        }
        if ($c -eq '`') {
            $k = $i + 1
            while ($k -lt $n -and $Text[$k] -ne '`') { if ($Text[$k] -eq '\') { $k++ }; $k++ }
            if ($k -ge $n) { return $null }
            $sub = Get-AASimpleCommands -Text $Text.Substring($i + 1, $k - $i - 1) -Depth ($Depth + 1)
            if ($null -eq $sub) { return $null }
            foreach ($s in $sub) { [void]$out.Add($s) }
            [void]$cur.Append($Text.Substring($i, $k - $i + 1))
            $i = $k
            continue
        }
        if (-not $inDq) {
            $sep = $false
            if ($c -eq ';' -or $c -eq "`n" -or $c -eq "`r") { $sep = $true }
            elseif ($c -eq '|') { $sep = $true; if ($nx -eq '|') { $i++ } elseif ($nx -eq '&') { $i++ } }
            elseif ($c -eq '&') {
                $prev = if ($i -gt 0) { $Text[$i - 1] } else { [char]0 }
                if ($nx -eq '&') { $sep = $true; $i++ }
                elseif ($prev -ne '>' -and $nx -ne '>') { $sep = $true }   # lone & (background)
            }
            if ($sep) {
                $t = $cur.ToString().Trim()
                if ($t.Length -gt 0) { [void]$out.Add($t) }
                [void]$cur.Clear()
                continue
            }
        }
        [void]$cur.Append($c)
    }
    if ($inDq) { return $null }
    $t = $cur.ToString().Trim()
    if ($t.Length -gt 0) { [void]$out.Add($t) }
    return ,@($out.ToArray())
}

# One quote-aware shell word starting at $Pos (after whitespace). Returns end index (exclusive).
function Skip-AAWord {
    param([string]$S, [int]$Pos)
    $n = $S.Length
    $i = $Pos
    while ($i -lt $n -and $S[$i] -notmatch '\s') {
        $c = $S[$i]
        if ($c -eq '\') { $i += 2; continue }
        if ($c -eq "'") { $j = $S.IndexOf("'", $i + 1); if ($j -lt 0) { return $n }; $i = $j + 1; continue }
        if ($c -eq '"') {
            $i++
            while ($i -lt $n -and $S[$i] -ne '"') {
                if ($S[$i] -eq '\') { $i++ }
                elseif ($S[$i] -eq '$' -and ($i + 1) -lt $n -and $S[$i + 1] -eq '(') {
                    $k = Find-AACloseParen -S $S -Open ($i + 1); if ($k -lt 0) { return $n }; $i = $k
                }
                $i++
            }
            $i++; continue
        }
        if ($c -eq '$' -and ($i + 1) -lt $n -and $S[$i + 1] -eq '(') {
            $k = Find-AACloseParen -S $S -Open ($i + 1); if ($k -lt 0) { return $n }; $i = $k + 1; continue
        }
        if ($c -eq '`') { $j = $S.IndexOf('`', $i + 1); if ($j -lt 0) { return $n }; $i = $j + 1; continue }
        $i++
    }
    return [Math]::Min($i, $n)
}

# True when the segment text redirects output to a file (other than the
# harmless /dev/null and fd-duplication forms). Quote-aware; $(...) bodies are
# judged as their own segments.
function Test-AAFileRedirect {
    param([string]$Seg)
    $t = [regex]::Replace($Seg, '\$\((?:[^()]|\((?:[^()])*\))*\)', '')   # drop one level of $(...)
    $t = [regex]::Replace($t, '"(?:\\.|[^"\\])*"', '""')
    $t = [regex]::Replace($t, '''[^'']*''', "''")
    $t = [regex]::Replace($t, '(?<![\w])\d*>&-?\d*', '')                  # 2>&1, >&2
    $t = [regex]::Replace($t, '(?<![\w])(?:\d*|&)>>?\s*/dev/null\b', '')   # >/dev/null, 2>/dev/null, &>/dev/null
    return ($t -match '>')
}

# Hard-deny-like patterns, checked on RAW text of the command and each segment
# (superset of the hook's quote-stripped chain, so $(rm -rf x) inside double
# quotes is still caught).
function Test-AAHardDenyLike {
    param([string]$Text)
    if ($Text -match '\brm\s+(-[a-zA-Z]*r[a-zA-Z]*f|-[a-zA-Z]*f[a-zA-Z]*r)') { return $true }
    if ($Text -match '\bdel\b.+(/f|/s|/q)|\brmdir\b.+/s') { return $true }
    if ($Text -match '\bgit\s+reset\s+--hard\b|\bgit\s+restore\s+\.\b|\bgit\s+checkout\s+--\s+\.') { return $true }
    if ($Text -match '\bgit\s+clean\s+-[a-zA-Z]*f|\bgit\s+push\s+(--force|-f)\b|\bgit\s+branch\s+-D\b') { return $true }
    if ($Text -match '(?<![\w-])-Force\b') { return $true }
    if ($Text -match '\bssh\b' -and $Text -match 'git\.synology\.inc') { return $true }
    return $false
}

# A rule "Bash(pattern)" matches a segment: -like wildcards, plus the legacy
# "prefix:*" form (= prefix alone or prefix followed by a space and anything).
function Test-AARuleMatch {
    param([string]$Seg, [string[]]$Rules)
    foreach ($r in $Rules) {
        if ($r -notmatch '^Bash\((.*)\)$') { continue }
        $p = $Matches[1]
        try {
            if ($p.EndsWith(':*')) {
                $pre = $p.Substring(0, $p.Length - 2)
                if ($Seg -eq $pre -or $Seg -like ($pre + ' *')) { return $true }
            }
            if ($Seg -like $p) { return $true }
        } catch { }
    }
    return $false
}

$script:AA_PURE_BUILTINS = @('[', '[[', 'test', 'true', 'false', ':')

# Judge one simple command. Returns $null when it contributes nothing to check
# (keyword, for-list, bare assignment), else a hashtable { reason; text } where
# reason is $null if covered/acceptable, or a string explaining the refusal.
function Test-AASegment {
    param([string]$Seg, [string[]]$Allow, [string[]]$Deny)
    $s = $Seg.Trim()
    if (Test-AAHardDenyLike -Text $s) { return 'hard-deny-like' }
    if (Test-AAFileRedirect -Seg $s) { return 'file-redirect' }
    # keywords
    while ($true) {
        if ($s -match '^(?:done|fi|esac|do|then|else|\})\s*$') { return $null }
        if ($s -match '^done\s*<\s*\S+\s*$') { return $null }
        if ($s -match '^for\s+[A-Za-z_]\w*(\s+in\b.*)?$') { return $null }
        if ($s -match '^(?:do|then|else|elif|if|while|until|!)\s+(.+)$') { $s = $Matches[1].Trim(); continue }
        break
    }
    # leading assignments
    $pos = 0
    while ($true) {
        $m = [regex]::Match($s.Substring($pos), '^\s*([A-Za-z_][A-Za-z0-9_]*)\+?=')
        if (-not $m.Success) { break }
        if ($m.Groups[1].Value -in @('PATH', 'LD_PRELOAD', 'LD_LIBRARY_PATH', 'IFS', 'BASH_ENV', 'ENV', 'SHELLOPTS', 'PS4', 'PROMPT_COMMAND')) { return 'dangerous-assignment' }
        $start = $pos + $m.Length
        $pos = Skip-AAWord -S $s -Pos $start
    }
    $s = $s.Substring($pos).Trim()
    if (-not $s) { return $null }
    # literal command name
    $nameEnd = Skip-AAWord -S $s -Pos 0
    $name = $s.Substring(0, $nameEnd)
    if ($name -match '[$`(){}<>*?\[]' -and $name -notin $script:AA_PURE_BUILTINS) { return 'dynamic-command-name' }
    $bare = $name.Trim('"', "'")
    if ($bare -in @('eval', 'source', '.', 'exec', 'trap', 'alias', 'unalias', 'builtin', 'command')) { return 'forbidden-command' }
    if ($s -match '^(?:\S*[/\\])?(?:bash|sh|zsh|dash|ksh)(?:\.exe)?\s(?:.*\s)?-[a-zA-Z]*c\b') { return 'shell-dash-c' }
    if ($s -match '^(?:\S*[/\\])?(?:powershell|pwsh)(?:\.exe)?\s(?:.*\s)?-(?:c|command|ec|encodedcommand)\b') { return 'powershell-command' }
    if ($bare -in $script:AA_PURE_BUILTINS) { return $null }
    if (Test-AARuleMatch -Seg $s -Rules $Deny) { return 'deny-or-ask-rule' }
    if (-not (Test-AARuleMatch -Seg $s -Rules $Allow)) { return 'no-rule' }
    return $null
}

# Decision for one command. Returns @{ allow = $true|$false; reason = '...'; segments = N }.
function Get-AutoAllowDecision {
    param([string]$Cmd, [string[]]$AllowRules, [string[]]$DenyRules)
    $res = @{ allow = $false; reason = ''; segments = 0 }
    if (-not $Cmd) { $res.reason = 'empty'; return $res }
    if (Test-AAHardDenyLike -Text $Cmd) { $res.reason = 'hard-deny-like'; return $res }
    $segs = Get-AASimpleCommands -Text $Cmd
    if ($null -eq $segs) { $res.reason = 'unparseable'; return $res }
    if (@($segs).Count -eq 0) { $res.reason = 'no-segments'; return $res }
    $judged = 0
    foreach ($seg in $segs) {
        $why = Test-AASegment -Seg $seg -Allow $AllowRules -Deny $DenyRules
        if ($why) { $res.reason = "$why : $seg"; return $res }
        $judged++
    }
    $res.allow = $true
    $res.segments = $judged
    return $res
}

# Permission rule strings of one kind ('allow','deny','ask') from settings files.
function Get-AARules {
    param([string[]]$Files, [string]$Kind)
    $all = @()
    foreach ($f in $Files) {
        if (-not $f -or -not (Test-Path -LiteralPath $f)) { continue }
        try {
            $s = [System.IO.File]::ReadAllText($f, [System.Text.Encoding]::UTF8) | ConvertFrom-Json
            if ($s.permissions -and $s.permissions.$Kind) { $all += @($s.permissions.$Kind) }
        } catch { }
    }
    return @($all | Select-Object -Unique)
}
