# upstream-baseline.ps1 (v2.27.0)
# Dot-sourced by synology-git-backend.ps1. Pure functions, no ssh of their own: every git call goes through a
# -RunGit scriptblock that takes an argument array and returns @{ Code = <int>; Out = <string> }, so the same logic
# runs against the NAS main tree (via the backend's ssh runner) and against a temporary local repo in tests.
#
# Upstream baseline rule: "published", "which paths changed" and "state before the change" are judged against the
# upstream commit (<remote>/<branch> after a fetch, or a given sha), never against the NAS main tree or a local
# clone's working files. Both can lag upstream or carry another session's uncommitted files.
# ASCII only.

function Test-UbName([string]$Value, [string]$Pattern) {
    return ($Value -match $Pattern -and -not $Value.StartsWith('-'))
}

function Get-UpstreamTip {
    # Fetch <Remote> <Branch> into FETCH_HEAD and return its commit sha. Branch defaults to the current branch of the
    # repo the runner operates in. Fails closed: an unreachable upstream is unverifiable, never "assume current".
    param([scriptblock]$RunGit, [string]$Remote, [string]$Branch)
    if (-not (Test-UbName $Remote '^[A-Za-z0-9._-]+$')) { throw "invalid upstream remote name: '$Remote'" }
    if (-not $Branch) {
        $b = & $RunGit @('symbolic-ref', '--short', '-q', 'HEAD')
        if ($b.Code -ne 0 -or -not "$($b.Out)".Trim()) { throw 'cannot determine the branch (detached HEAD?): pass -BranchName' }
        $Branch = "$($b.Out)".Trim()
    }
    if (-not (Test-UbName $Branch '^[A-Za-z0-9._/-]+$')) { throw "invalid branch name: '$Branch'" }
    $f = & $RunGit @('fetch', '-q', $Remote, $Branch)
    if ($f.Code -ne 0) { throw "could not fetch '$Remote' '$Branch' -- upstream is unverifiable (network/auth failure, or remote misconfigured). Treat as NOT published. $($f.Out)" }
    $t = & $RunGit @('rev-parse', '--verify', '-q', 'FETCH_HEAD^{commit}')
    $sha = "$($t.Out)".Trim()
    if ($t.Code -ne 0 -or $sha -notmatch '^[0-9a-f]{40}$') { throw "fetched '$Remote' '$Branch' but FETCH_HEAD is not a commit" }
    return [pscustomobject]@{ Remote = $Remote; Branch = $Branch; Sha = $sha }
}

function Test-CommitPublished {
    # Is <Commit> (default: the repo's own HEAD) reachable from the upstream tip? The repo's lag behind upstream is
    # reported, but it never decides the result. A failure names exactly one cause with a fixed marker string:
    #   NOT PUSHED TO UPSTREAM  -- upstream does not have the commit (the second hop is missing)
    #   MAIN TREE LAGS UPSTREAM -- the repo is behind upstream and does not know the commit either
    param([scriptblock]$RunGit, [string]$Remote, [string]$Branch, [string]$Commit)
    $tip = Get-UpstreamTip -RunGit $RunGit -Remote $Remote -Branch $Branch
    $h = & $RunGit @('rev-parse', '--verify', '-q', 'HEAD^{commit}')
    $mainHead = if ($h.Code -eq 0) { "$($h.Out)".Trim() } else { '' }
    $lag = $false
    if ($mainHead -and $mainHead -ne $tip.Sha) {
        $a = & $RunGit @('merge-base', '--is-ancestor', $mainHead, $tip.Sha)
        $lag = ($a.Code -eq 0)
    }
    $target = ''
    $known = $false
    if ($Commit) {
        if (-not (Test-UbName $Commit '^[A-Za-z0-9._/-]+$')) { throw "invalid -Commit: '$Commit'" }
        $c = & $RunGit @('rev-parse', '--verify', '-q', ($Commit + '^{commit}'))
        if ($c.Code -eq 0 -and "$($c.Out)".Trim()) { $target = "$($c.Out)".Trim(); $known = $true } else { $target = $Commit }
    } else {
        $target = $mainHead
        $known = [bool]$mainHead
    }
    if (-not $target) { throw 'nothing to verify: the repository has no commits; pass -Commit <sha>' }
    $inUp = $false
    if ($known) {
        $r = & $RunGit @('merge-base', '--is-ancestor', $target, $tip.Sha)
        $inUp = ($r.Code -eq 0)
    }
    $up = "$($tip.Remote)/$($tip.Branch)"
    $res = [ordered]@{ Ok = $inUp; Lag = $lag; Target = $target; MainHead = $mainHead; Tip = $tip.Sha; Message = '' }
    if ($inUp) {
        $m = "OK verify-published: commit $target is in $up ($($tip.Sha))."
        if ($lag) { $m += " NOTE: the NAS main tree lags upstream (HEAD $mainHead, upstream $($tip.Sha)); that does not change this result. Read published content with: read -Ref $up (or fetch-upstream-ref for a local clone)." }
        $res.Message = $m
    } elseif ($known -or -not $lag) {
        $res.Message = "verify-published FAILED: NOT PUSHED TO UPSTREAM: commit $target is not in $up ($($tip.Sha)). The first hop may have landed, but upstream does not have it. Do not report this as published."
    } else {
        $res.Message = "verify-published FAILED: MAIN TREE LAGS UPSTREAM and commit $target is not in $up ($($tip.Sha)): the NAS main tree is behind upstream and does not know this commit, so it was not published from there. Check the sha and branch; judge by upstream, not by the main tree."
    }
    return [pscustomobject]$res
}

function Resolve-UpstreamBaselineRef {
    # -Ref given -> that ref/sha as is (validated). Otherwise the upstream tip after a fetch.
    param([scriptblock]$RunGit, [string]$Remote, [string]$Branch, [string]$Ref)
    if ($Ref) {
        if (-not (Test-UbName $Ref '^[A-Za-z0-9._/-]+$')) { throw "-Ref has illegal characters: $Ref" }
        return $Ref
    }
    return (Get-UpstreamTip -RunGit $RunGit -Remote $Remote -Branch $Branch).Sha
}

function Invoke-UpstreamRevParse {
    param([scriptblock]$RunGit, [string]$Remote, [string]$Branch, [string]$Ref)
    $r = Resolve-UpstreamBaselineRef -RunGit $RunGit -Remote $Remote -Branch $Branch -Ref $Ref
    $o = & $RunGit @('rev-parse', '--verify', ($r + '^{commit}'))
    if ($o.Code -ne 0) { throw "rev-parse: '$r' does not resolve to a commit. $($o.Out)" }
    return "$($o.Out)".Trim()
}

function Invoke-UpstreamLog {
    param([scriptblock]$RunGit, [string]$Remote, [string]$Branch, [string]$Ref, [int]$Count = 10, [string[]]$PathList = @())
    $r = Resolve-UpstreamBaselineRef -RunGit $RunGit -Remote $Remote -Branch $Branch -Ref $Ref
    $a = @('log', '-n', "$Count", '--oneline', $r)
    if ($PathList.Count) { $a += '--'; $a += $PathList }
    $o = & $RunGit $a
    if ($o.Code -ne 0) { throw "log failed for '$r'. $($o.Out)" }
    return "$($o.Out)".TrimEnd()
}

function Invoke-UpstreamDiffPaths {
    param([scriptblock]$RunGit, [string]$Remote, [string]$Branch, [string]$Ref, [string]$BaseRef, [string[]]$PathList)
    if (-not (Test-UbName $BaseRef '^[A-Za-z0-9._/~^-]+$')) { throw "-BaseRef has illegal characters: $BaseRef" }
    $r = Resolve-UpstreamBaselineRef -RunGit $RunGit -Remote $Remote -Branch $Branch -Ref $Ref
    $o = & $RunGit (@('diff', '--name-only', $BaseRef, $r, '--') + $PathList)
    if ($o.Code -ne 0) { throw "diff-paths failed ($BaseRef..$r). $($o.Out)" }
    return "$($o.Out)".TrimEnd()
}

function Test-OriginIsNasMainTree {
    # Is <Url> the NAS main tree (host, port and repo path as the backend is configured)? Accepts ssh://user@host:port/path and
    # scp-like user@host:path (port 22). A trailing slash and a .git suffix on the path are ignored. Anything else (a local
    # path, https, another host, port or path) is not the main tree.
    param([string]$Url, [string]$RemoteHost, [int]$Port, [string]$RemoteRoot)
    if (-not $Url -or -not $RemoteHost -or -not $RemoteRoot) { return $false }
    $h = ''; $p = 22; $path = ''
    if ($Url -match '^ssh://(?:[^@/]+@)?([^:/]+)(?::(\d+))?(/.*)$') {
        $h = $Matches[1]; if ($Matches[2]) { $p = [int]$Matches[2] }; $path = $Matches[3]
    } elseif ($Url -match '^[^@/\\:]+@([^:/\\]+):(?!//)(.*)$') {
        $h = $Matches[1]; $path = $Matches[2]
    } else { return $false }
    $norm = { param($x) $y = "$x".TrimEnd('/'); if ($y.EndsWith('.git')) { $y = $y.Substring(0, $y.Length - 4) }; $y.TrimEnd('/') }
    return ($h -ieq $RemoteHost -and $p -eq $Port -and (& $norm $path) -ceq (& $norm $RemoteRoot))
}

function Invoke-FetchUpstreamRef {
    # Fetch the upstream tip into a private ref refs/sgb/upstream/<remote>/<branch> of a local clone. A private ref
    # outside refs/heads: working files, index, HEAD and every branch stay untouched. With -Commit it also checks the
    # commit is part of that tip's history. -DryRun reports the plan and changes nothing.
    # -GetNasRunGit (a runner on the NAS main tree) is given when the clone's origin IS that main tree: the tip fetched from it
    # is then only hop 1 and can lag the real upstream. The real tip is read through the runner (Get-UpstreamTip) and compared;
    # anything but equal fails closed, deletes the private ref and prints no OK line.
    param([string]$Repo, [string]$Remote = 'origin', [string]$Branch, [string]$Commit, [switch]$DryRun, [scriptblock]$GetNasRunGit)
    if (-not $Repo -or -not (Test-Path -LiteralPath $Repo)) { throw "-LocalRepo not found: $Repo" }
    $run = { param($a) $ErrorActionPreference = 'Continue'; $o = & git -C $Repo @a 2>&1; [pscustomobject]@{ Code = $LASTEXITCODE; Out = (($o | ForEach-Object { "$_" }) -join "`n") } }.GetNewClosure()
    $top = & $run @('rev-parse', '--git-dir')
    if ($top.Code -ne 0) { throw "-LocalRepo is not a git repository: $Repo" }
    if (-not (Test-UbName $Remote '^[A-Za-z0-9._-]+$')) { throw "invalid upstream remote name: '$Remote'" }
    if (-not $Branch) {
        $b = & $run @('symbolic-ref', '--short', '-q', 'HEAD')
        if ($b.Code -ne 0 -or -not "$($b.Out)".Trim()) { throw 'cannot determine the branch (detached HEAD?): pass -BranchName' }
        $Branch = "$($b.Out)".Trim()
    }
    if (-not (Test-UbName $Branch '^[A-Za-z0-9._/-]+$')) { throw "invalid branch name: '$Branch'" }
    if ($Commit -and -not (Test-UbName $Commit '^[0-9A-Fa-f]{7,40}$')) { throw "invalid -Commit (hex sha expected): '$Commit'" }
    $priv = "refs/sgb/upstream/$Remote/$Branch"
    if ($DryRun) { return "DRY RUN fetch-upstream-ref: would fetch $Remote $Branch into private ref $priv in $Repo (working files, index, HEAD and branches untouched)." }
    # fetch from the remote's URL, not its name: a named fetch also moves refs/remotes/<remote>/<branch>, and this action
    # promises to touch nothing but its private ref
    $u = & $run @('remote', 'get-url', $Remote)
    $url = "$($u.Out)".Trim()
    if ($u.Code -ne 0 -or -not $url) { throw "fetch-upstream-ref: remote '$Remote' is not configured in $Repo" }
    $f = & $run @('fetch', '-q', '--no-tags', $url, "+refs/heads/${Branch}:$priv")
    if ($f.Code -ne 0) { throw "fetch-upstream-ref: could not fetch '$Remote' '$Branch' into $priv -- upstream unverifiable. $($f.Out)" }
    $s = & $run @('rev-parse', '--verify', '-q', ($priv + '^{commit}'))
    $sha = "$($s.Out)".Trim()
    if ($s.Code -ne 0 -or $sha -notmatch '^[0-9a-f]{40}$') { throw "fetch-upstream-ref: $priv is not a commit after fetch" }
    if ($Commit) {
        $c = & $run @('rev-parse', '--verify', '-q', ($Commit + '^{commit}'))
        if ($c.Code -ne 0) { throw "fetch-upstream-ref: commit $Commit is not known after fetching $Remote $Branch -- NOT PUSHED TO UPSTREAM." }
        $a = & $run @('merge-base', '--is-ancestor', "$($c.Out)".Trim(), $sha)
        if ($a.Code -ne 0) { throw "fetch-upstream-ref: commit $Commit is not in $priv ($sha) -- NOT PUSHED TO UPSTREAM." }
    }
    if ($GetNasRunGit) {
        $fail = {
            param($m)
            [void](& $run @('update-ref', '-d', $priv))
            throw $m
        }
        $unv = -join ([char[]](0x4E0A, 0x6E38, 0x7121, 0x6CD5, 0x9A57, 0x8B49))
        $tip = $null
        try { $tip = Get-UpstreamTip -RunGit $GetNasRunGit -Remote $Remote -Branch $Branch } catch { & $fail "fetch-upstream-ref: $unv -- the NAS main tree could not read the real upstream tip of '$Remote' '$Branch', so $sha cannot be trusted. $($_.Exception.Message)" }
        if ($tip.Sha -ne $sha) {
            $a = & $GetNasRunGit @('merge-base', '--is-ancestor', $sha, $tip.Sha)
            if ($a.Code -eq 0) {
                & $fail "fetch-upstream-ref: MAIN TREE LAGS UPSTREAM -- the clone's origin is the NAS main tree, which is at $sha while the real upstream tip of '$Remote' '$Branch' is $($tip.Sha). Fast-forward it with: merge-ff -BranchName $Remote/$Branch, then git fetch $Remote and run fetch-upstream-ref again."
            }
            & $fail "fetch-upstream-ref: NOT PUSHED TO UPSTREAM -- the NAS main tree tip $sha of '$Branch' is not the real upstream tip $($tip.Sha) and is not behind it (it is ahead or has diverged). Compare with verify-published."
        }
    }
    return "OK fetch-upstream-ref: $priv -> $sha. Read published content with: git show ${priv}:<path> (no checkout needed)."
}

function Invoke-FastForwardVerified {
    # merge-ff core: `git merge --ff-only <TargetSha>` through -RunGit (the NAS main tree), then read HEAD back. A merge that
    # exits 0 but leaves HEAD elsewhere is a failure with no OK line. The text says only the NAS main tree moved.
    param([scriptblock]$RunGit, [string]$Branch, [string]$TargetSha, [string]$Remote = 'origin')
    if ($TargetSha -notmatch '^[0-9a-f]{40}$') { throw "merge-ff: target is not a full commit sha: '$TargetSha'" }
    $m = & $RunGit @('merge', '--ff-only', $TargetSha)
    if ($m.Code -ne 0) { throw "merge-ff: git merge --ff-only $TargetSha failed. $($m.Out)" }
    $h = & $RunGit @('rev-parse', 'HEAD')
    $head = "$($h.Out)".Trim()
    if ($h.Code -ne 0 -or $head -ne $TargetSha) { throw "merge-ff: HEAD is '$head' after merge --ff-only but the target is $TargetSha; not reporting success." }
    return "OK merge-ff: the NAS main tree was fast-forwarded: $Branch is now at $head (not pushed; use verify-published to compare with upstream). The local clone is untouched: run git fetch $Remote to update its $Remote/<branch>."
}

function Get-PublishedHint {
    # Printed after a successful sync-upload-ahead -TempWorktree publish: the NAS main tree and local clones may now
    # lag upstream, so say which sha was published and how to read it back from upstream.
    param([string]$Sha, [string]$Branch)
    return @(
        "PUBLISHED sha: $Sha (upstream branch $Branch)",
        "Next: the NAS main tree and local clones may now lag upstream; judge by upstream, not by them. Use -Action fetch-upstream-ref -LocalRepo <clone> -BranchName $Branch -Commit $Sha to fetch the upstream commit into a private ref, -Action verify-published -Commit $Sha to confirm it is on upstream, or -Action read -Ref origin/$Branch to read content."
    )
}

# ---- v2.22.0: upload guard ---------------------------------------------------------------------------------------
# A whole-file upload replaces the upstream copy. The caller declares the commit it edited from (-BaseCommit); the
# upload is refused when upstream changed that file since then and the upload is not upstream's own content. This
# is judged against the freshly fetched upstream commit and is independent of the force switch and of any .basehash
# sidecar (a sidecar only proves the last read, not the commit the edit started from).

function Get-GitBlobSha {
    # sha1 of "blob <len>\0<bytes>", the same value `git hash-object --no-filters` prints.
    param([byte[]]$Bytes)
    $head = [Text.Encoding]::ASCII.GetBytes("blob $($Bytes.Length)`0")
    $all = New-Object byte[] ($head.Length + $Bytes.Length)
    [Array]::Copy($head, 0, $all, 0, $head.Length)
    [Array]::Copy($Bytes, 0, $all, $head.Length, $Bytes.Length)
    $sha = [Security.Cryptography.SHA1]::Create()
    return (($sha.ComputeHash($all) | ForEach-Object { $_.ToString('x2') }) -join '')
}

function Test-UploadBaseCurrent {
    # Returns [pscustomobject]@{ Ok; Message }. Fails closed: anything not provable is refused.
    param([scriptblock]$RunGit, [string]$UpstreamRef, [string]$BaseCommit, [string]$Path, [string]$UploadBlob)
    function Refuse([string]$m) { return [pscustomobject]@{ Ok = $false; Message = "upload-guard: refusing to overwrite '$Path'. $m" } }
    if (-not (Test-UbName $UpstreamRef '^[A-Za-z0-9._/-]+$')) { return (Refuse "invalid upstream ref '$UpstreamRef'.") }
    if ($Path -match '[\x00-\x1f]' -or $Path.StartsWith('-') -or $Path -match '(^|/)\.\.(/|$)') { return (Refuse 'illegal path.') }
    $u = & $RunGit @('rev-parse', '--verify', '-q', "${UpstreamRef}:$Path")
    $upBlob = "$($u.Out)".Trim()
    if ($u.Code -ne 0 -or $upBlob -notmatch '^[0-9a-f]{40}$') {
        # absent upstream: only a new file may be uploaded; a declared base must still be a real commit
        if ($BaseCommit) {
            if (-not (Test-UbName $BaseCommit '^[0-9A-Fa-f]{7,40}$')) { return (Refuse "-BaseCommit must be a hex sha, got '$BaseCommit'.") }
            $c = & $RunGit @('rev-parse', '--verify', '-q', "${BaseCommit}^{commit}")
            if ($c.Code -ne 0) { return (Refuse "-BaseCommit $BaseCommit is not a commit known upstream (publish it or pick the commit you read from).") }
        }
        return [pscustomobject]@{ Ok = $true; Message = 'new file upstream' }
    }
    if ($UploadBlob -eq $upBlob) { return [pscustomobject]@{ Ok = $true; Message = 'upload equals the upstream copy' } }
    if (-not $BaseCommit) {
        return (Refuse "the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'read -Ref', or 'git merge-base <upstream> HEAD' in your clone); the force switch does not waive this.")
    }
    if (-not (Test-UbName $BaseCommit '^[0-9A-Fa-f]{7,40}$')) { return (Refuse "-BaseCommit must be a hex sha, got '$BaseCommit'.") }
    $c = & $RunGit @('rev-parse', '--verify', '-q', "${BaseCommit}^{commit}")
    $baseSha = "$($c.Out)".Trim()
    if ($c.Code -ne 0 -or $baseSha -notmatch '^[0-9a-f]{40}$') { return (Refuse "-BaseCommit $BaseCommit is not a commit known upstream (publish it or pick the commit you read from).") }
    $b = & $RunGit @('rev-parse', '--verify', '-q', "${baseSha}:$Path")
    $baseBlob = "$($b.Out)".Trim()
    if ($b.Code -eq 0 -and $baseBlob -eq $upBlob) { return [pscustomobject]@{ Ok = $true; Message = 'upstream copy unchanged since the base commit' } }
    $d = & $RunGit @('diff', '--no-color', '-U1', $baseSha, $UpstreamRef, '--', $Path)
    $lines = @("$($d.Out)" -split "`n" | Select-Object -First 40)
    return (Refuse ("upstream changed this file since your base ($baseSha). Re-read it (read -Ref), reapply your edit on top, and upload again.`n  changed upstream since your base:`n" + (($lines | ForEach-Object { "    $_" }) -join "`n")))
}

# ---- v2.23.0: restore the clone's working copy of a published file ----
# After sync-upload-ahead publishes, a FileMap 'local' that is the local clone's own working copy of the published path
# (same path relative to the work tree top level as 'remote') is an uncommitted copy of what is now published; it keeps the
# clone dirty (the sync-status DIRTY / install refusal that peers then cannot attribute). This function reverts such a copy
# only when its blob is byte-identical to the blob the published commit holds, so no work can be lost; a differing copy is
# only reported. No ssh of its own: the published blob comes from the -GetPublishedBlob scriptblock (param($remotePath) ->
# 40-hex blob sha or $null), so the same logic runs against the NAS commit and against a temp repo in tests.
# Output lines: 'RESTORED: <path>' and 'LEFT: <path> (<reason>)'. ASCII only.
function Restore-PublishedLocalCopies {
    param([object[]]$Entries, [scriptblock]$GetPublishedBlob)
    $prevEAP = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try {
        foreach ($e in @($Entries)) {
            $local = [string]$e.local; $remote = ([string]$e.remote).Trim('/')
            if (-not $local -or -not $remote -or -not (Test-Path -LiteralPath $local -PathType Leaf)) { continue }
            $full = (Resolve-Path -LiteralPath $local).ProviderPath
            $dir = Split-Path -Parent $full
            $leaf = Split-Path -Leaf $full
            $top = @(& git -C $dir rev-parse --show-toplevel 2>$null | ForEach-Object { "$_" })
            if ($LASTEXITCODE -ne 0 -or $top.Count -eq 0 -or -not $top[0].Trim()) { continue }
            $prefix = @(& git -C $dir rev-parse --show-prefix 2>$null | ForEach-Object { "$_" })
            if ($LASTEXITCODE -ne 0) { continue }
            $rel = ($(if ($prefix.Count -gt 0) { $prefix[0].Trim() } else { '' })) + $leaf
            if ($rel -cne $remote) { continue }
            $topDir = $top[0].Trim()
            $st = @(& git -C $topDir status --porcelain -- $rel 2>$null | ForEach-Object { "$_" })
            if ($st.Count -eq 0) { continue }
            $localBlob = (@(& git -C $topDir hash-object --no-filters -- $rel 2>$null | ForEach-Object { "$_" }) | Select-Object -First 1)
            $pubBlob = $null
            try { $pubBlob = "$(& $GetPublishedBlob $remote)".Trim() } catch { $pubBlob = $null }
            if ($pubBlob -notmatch '^[0-9a-f]{40}$') { Write-Output "LEFT: $rel (published blob could not be read)"; continue }
            if ("$localBlob".Trim() -ne $pubBlob) { Write-Output "LEFT: $rel (differs from the published copy)"; continue }
            & git -C $topDir ls-files --error-unmatch -- $rel 2>$null | Out-Null
            if ($LASTEXITCODE -eq 0) {
                & git -C $topDir checkout HEAD -- $rel 2>$null | Out-Null
                if ($LASTEXITCODE -ne 0) { Write-Output "LEFT: $rel (git checkout HEAD failed)"; continue }
            } else {
                Remove-Item -LiteralPath $full
            }
            Write-Output "RESTORED: $rel"
        }
    } finally { $ErrorActionPreference = $prevEAP }
}

function Test-CommitsSupersededByUpstream {
    # realign-main-tree proof: for every commit in <Tip>..<Head>, every path it touched must have the same blob at
    # <Tip> (or be absent at both). Returns Ok, CommitCount and Diffs (Commit, Path, Kind). Reads only; never writes.
    param([scriptblock]$RunGit, [string]$Head, [string]$Tip)
    foreach ($s in @($Head, $Tip)) { if ($s -notmatch '^[0-9a-f]{40}$') { throw "not a full commit sha: '$s'" } }
    $l = & $RunGit @('rev-list', '--reverse', "$Tip..$Head")
    if ($l.Code -ne 0) { throw "git rev-list failed: $($l.Out)" }
    $commits = @("$($l.Out)" -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $diffs = @()
    foreach ($c in $commits) {
        $t = & $RunGit @('-c', 'core.quotepath=false', 'diff-tree', '--no-commit-id', '--name-only', '-r', '--no-renames', '--root', '-m', $c)
        if ($t.Code -ne 0) { throw "git diff-tree failed for ${c}: $($t.Out)" }
        $paths = @("$($t.Out)" -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ } | Select-Object -Unique)
        foreach ($p in $paths) {
            $cb = & $RunGit @('rev-parse', '--verify', '-q', "${c}:$p")
            $tb = & $RunGit @('rev-parse', '--verify', '-q', "${Tip}:$p")
            $cs = if ($cb.Code -eq 0) { "$($cb.Out)".Trim() } else { $null }
            $ts = if ($tb.Code -eq 0) { "$($tb.Out)".Trim() } else { $null }
            if ($cs -eq $ts) { continue }
            $kind = if (-not $cs) { 'deleted-in-commit-but-present-at-tip' } elseif (-not $ts) { 'missing-at-tip' } else { 'content-differs' }
            $diffs += [pscustomobject]@{ Commit = $c; Path = $p; Kind = $kind }
        }
    }
    return [pscustomobject]@{ Ok = ($diffs.Count -eq 0); CommitCount = $commits.Count; Diffs = $diffs }
}

# ---- v2.28.0: reclaim the caller's own uploaded paths from a main tree ----
# push-files only uploads; when the main tree has moved on, what it leaves behind (modified tracked files, new untracked files)
# cannot be committed and blocks sync-upload-ahead -TempWorktree and realign-main-tree. This function reverts such a path
# only when its working copy is byte-identical to the caller's own file (so it is provably the caller's upload and no one
# else's work can be lost): a tracked path goes back to HEAD, a path HEAD lacks is removed. Any path that cannot be proven
# the caller's makes the whole batch refuse and nothing is touched. Only -RunGit (param($a) -> Code, Out) is used, so the
# same logic runs against the NAS main tree and against a temp repo in tests.
# Entries: objects with 'remote' (repo-relative path) and 'blob' (git blob sha1 of the caller's local file).
# Returns Ok, AlreadyClean, Reclaimed, Clean, Foreign (Path, Reason). ASCII only.
function Get-ReclaimPathState {
    param([scriptblock]$RunGit, [string]$Path)
    $h = & $RunGit @('rev-parse', '--verify', '-q', "HEAD:$Path")
    $head = $null
    if ($h.Code -eq 0 -and "$($h.Out)".Trim() -match '^[0-9a-f]{40}$') {
        $head = "$($h.Out)".Trim()
        $t = & $RunGit @('cat-file', '-t', $head)
        if ("$($t.Out)".Trim() -ne 'blob') { return [pscustomobject]@{ Bad = 'HEAD holds a directory or non-file at this path' } }
    }
    $i = & $RunGit @('ls-files', '-s', '--', $Path)
    $idxLines = @("$($i.Out)" -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($idxLines.Count -gt 1) { return [pscustomobject]@{ Bad = 'index holds several entries (conflict or directory)' } }
    $idx = $null
    if ($idxLines.Count -eq 1) {
        $m = [regex]::Match($idxLines[0], '^\d+ ([0-9a-f]{40}) 0\t')
        if (-not $m.Success) { return [pscustomobject]@{ Bad = 'index entry is in a conflict stage' } }
        $idx = $m.Groups[1].Value
    }
    $w = & $RunGit @('hash-object', '--no-filters', '--', $Path)
    $wt = if ($w.Code -eq 0 -and "$($w.Out)".Trim() -match '^[0-9a-f]{40}$') { "$($w.Out)".Trim() } else { $null }
    return [pscustomobject]@{ Bad = $null; Head = $head; Index = $idx; Work = $wt; Dirty = (($idx -ne $head) -or ($wt -ne $head)) }
}

function Invoke-ReclaimUploads {
    param([scriptblock]$RunGit, [object[]]$Entries)
    $foreign = New-Object System.Collections.ArrayList
    $clean = @(); $todo = @()
    foreach ($e in @($Entries)) {
        $p = ([string]$e.remote)
        $blob = ([string]$e.blob).Trim()
        if (-not $p -or $p.StartsWith('/') -or $p.StartsWith('-') -or $p -match '[\x00-\x1f]' -or $p -match '(^|/)\.\.(/|$)' -or $p -match '[\*?\[]') {
            [void]$foreign.Add([pscustomobject]@{ Path = $p; Reason = 'illegal path' }); continue
        }
        if ($blob -notmatch '^[0-9a-f]{40}$') { [void]$foreign.Add([pscustomobject]@{ Path = $p; Reason = 'no local blob sha' }); continue }
        $s = Get-ReclaimPathState -RunGit $RunGit -Path $p
        if ($s.Bad) { [void]$foreign.Add([pscustomobject]@{ Path = $p; Reason = $s.Bad }); continue }
        if (-not $s.Dirty) { $clean += $p; continue }
        if ($s.Work -ne $blob) {
            $why = if ($s.Work) { 'working copy differs from your upload (not provably yours)' } else { 'working copy is missing (not your upload)' }
            [void]$foreign.Add([pscustomobject]@{ Path = $p; Reason = $why }); continue
        }
        if ($s.Index -and $s.Index -ne $s.Head -and $s.Index -ne $blob) {
            [void]$foreign.Add([pscustomobject]@{ Path = $p; Reason = 'index holds content that is neither HEAD nor your upload' }); continue
        }
        if ($s.Head -and -not $s.Index) {
            [void]$foreign.Add([pscustomobject]@{ Path = $p; Reason = 'path is staged as deleted (not your upload)' }); continue
        }
        $todo += [pscustomobject]@{ Path = $p; InHead = [bool]$s.Head; InIndex = [bool]$s.Index }
    }
    if ($foreign.Count -gt 0) {
        return [pscustomobject]@{ Ok = $false; AlreadyClean = $false; Reclaimed = @(); Clean = $clean; Foreign = @($foreign) }
    }
    $done = @()
    foreach ($t in $todo) {
        if ($t.InHead) {
            $r = & $RunGit @('checkout', 'HEAD', '--', $t.Path)
        } else {
            if ($t.InIndex) { [void](& $RunGit @('rm', '-f', '--cached', '-q', '--', $t.Path)) }
            $r = & $RunGit @('clean', '-f', '-x', '-q', '--', $t.Path)
        }
        $after = Get-ReclaimPathState -RunGit $RunGit -Path $t.Path
        if ($r.Code -ne 0 -or $after.Bad -or $after.Dirty) {
            [void]$foreign.Add([pscustomobject]@{ Path = $t.Path; Reason = "reclaim did not leave the path clean: $($r.Out)" })
        } else { $done += $t.Path }
    }
    return [pscustomobject]@{ Ok = ($foreign.Count -eq 0); AlreadyClean = ($todo.Count -eq 0 -and $clean.Count -gt 0); Reclaimed = $done; Clean = $clean; Foreign = @($foreign) }
}

# ---- stash-list / stash-show / stash-drop helpers (v2.35.0) ----
# A stash file change counts as "present" when its new content equals the work tree file or the upstream tip file;
# a deletion counts as present when the file is gone from the work tree or from the upstream tip. Untracked files
# of the stash (commit <stash>^3) are compared the same way as additions.

function Get-StashEntries {
    param([scriptblock]$RunGit)
    $o = & $RunGit @('stash', 'list', '--format=%gd|%H|%s')
    if ($o.Code -ne 0) { throw "git stash list failed. $($o.Out)" }
    $rows = @()
    $i = 0
    foreach ($ln in ("$($o.Out)" -split "`n")) {
        $t = $ln.Trim()
        if (-not $t) { continue }
        $p = $t -split '\|', 3
        if ($p.Count -lt 3 -or $p[1] -notmatch '^[0-9a-f]{40}$') { continue }
        $rows += [pscustomobject]@{ index = $i; name = $p[0]; sha = $p[1]; subject = $p[2] }
        $i++
    }
    return ,$rows
}

function Resolve-StashRef {
    # -Ref is stash@{N} or a full 40-hex sha; returns the stash entry or throws.
    param([scriptblock]$RunGit, [string]$Ref, [bool]$ShaOnly = $false)
    if (-not $Ref) { throw ("-Ref required (a full 40-hex stash sha" + $(if (-not $ShaOnly) { ' or stash@{N}' } else { '' }) + ')') }
    $all = Get-StashEntries -RunGit $RunGit
    if ($Ref -match '^[0-9a-f]{40}$') {
        $hit = @($all | Where-Object { $_.sha -eq $Ref })
        if ($hit.Count -ne 1) { throw "sha $Ref is not in the stash list" }
        return $hit[0]
    }
    if (-not $ShaOnly -and $Ref -match '^stash@\{(\d+)\}$') {
        $hit = @($all | Where-Object { $_.index -eq [int]$Matches[1] })
        if ($hit.Count -ne 1) { throw "$Ref is not in the stash list" }
        return $hit[0]
    }
    throw "-Ref must be a full 40-hex stash sha$(if (-not $ShaOnly) { ' or stash@{N}' }): $Ref"
}

function Get-StashComparison {
    param([scriptblock]$RunGit, [string]$Sha, [string]$UpstreamSha)
    $files = @()
    $d = & $RunGit @('-c', 'core.quotepath=false', 'diff', '--name-status', '--no-renames', "$Sha^1", $Sha)
    if ($d.Code -ne 0) { throw "git diff for stash $Sha failed. $($d.Out)" }
    $items = @()
    foreach ($ln in ("$($d.Out)" -split "`n")) {
        if ($ln.Trim() -and $ln -match '^([AMDTU])\S*\t(.+)$') { $items += [pscustomobject]@{ Change = $Matches[1]; Path = $Matches[2]; Tree = $Sha } }
    }
    $u = & $RunGit @('rev-parse', '--verify', '-q', "$Sha^3")
    if ($u.Code -eq 0 -and "$($u.Out)".Trim() -match '^[0-9a-f]{40}$') {
        $l = & $RunGit @('-c', 'core.quotepath=false', 'ls-tree', '-r', '--name-only', "$Sha^3")
        if ($l.Code -ne 0) { throw "git ls-tree for stash $Sha^3 failed. $($l.Out)" }
        foreach ($ln in ("$($l.Out)" -split "`n")) { if ($ln.Trim()) { $items += [pscustomobject]@{ Change = 'A'; Path = $ln.Trim(); Tree = "$Sha^3" } } }
    }
    foreach ($it in $items) {
        $wt = & $RunGit @('hash-object', '--', $it.Path)
        $wtBlob = if ($wt.Code -eq 0) { "$($wt.Out)".Trim() } else { $null }
        $up = & $RunGit @('rev-parse', '--verify', '-q', "${UpstreamSha}:$($it.Path)")
        $upBlob = if ($up.Code -eq 0) { "$($up.Out)".Trim() } else { $null }
        if ($it.Change -eq 'D') {
            $sameWt = ($null -eq $wtBlob); $sameUp = ($null -eq $upBlob)
        } else {
            $sb = & $RunGit @('rev-parse', '--verify', '-q', "$($it.Tree):$($it.Path)")
            if ($sb.Code -ne 0) { throw "cannot read $($it.Path) in $($it.Tree). $($sb.Out)" }
            $sBlob = "$($sb.Out)".Trim()
            $sameWt = ($null -ne $wtBlob -and $wtBlob -eq $sBlob); $sameUp = ($null -ne $upBlob -and $upBlob -eq $sBlob)
        }
        $files += [pscustomobject]@{ path = $it.Path; change = $it.Change; same_in_worktree = $sameWt; same_in_upstream = $sameUp; present = ($sameWt -or $sameUp) }
    }
    $all = ($files.Count -gt 0) -and (@($files | Where-Object { -not $_.present }).Count -eq 0)
    return [pscustomobject]@{ sha = $Sha; upstream = $UpstreamSha; all_present = $all; files = @($files) }
}

function Invoke-StashDropGit {
    # Drop by sha: look the index up again right before the drop, so an earlier drop that shifted the indices cannot hit another stash.
    param([scriptblock]$RunGit, [string]$Sha)
    $e = Resolve-StashRef -RunGit $RunGit -Ref $Sha -ShaOnly $true
    $r = & $RunGit @('stash', 'drop', '-q', $e.name)
    if ($r.Code -ne 0) { throw "git stash drop $($e.name) failed. $($r.Out)" }
    $after = Get-StashEntries -RunGit $RunGit
    if (@($after | Where-Object { $_.sha -eq $Sha }).Count -ne 0) { throw "stash $Sha is still in the list after the drop" }
    return $e
}
