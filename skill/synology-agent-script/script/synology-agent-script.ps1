# synology-agent-script.ps1  v1.15.0
# v1.15.0 (git-fix-final-check): new action git-fix-final-check -Repos a,b -CloneRoot <dir> -RemoteBase <posix dir>. One call prints, per repo, local porcelain count,
#   local/NAS/upstream HEAD, NAS dirty count and the git-sync-branches counts; exit 1 and the repo listed when any layer differs. Local side uses plain git -C.
# v1.14.0 (py3-shim-install): installs bash shims python3/python for Git Bash (PYTHONHOME, PYTHONUTF8, /c/... argument conversion), optional bashrc PATH block.
# v1.13.0 (failure detail): the FAIL:<CODE> row recorded by git-sync-upload-ahead carries branch, local head, origin tip, published sha and the blocking, conflicting or dirty files in Detail.
# v1.12.0 (msys root and commit body): a Git-Bash-rewritten -RemoteRoot ending in /home/... is restored to the POSIX path before the action runs (ASCII NOTE on stderr); the git-sync-upload-ahead commit message carries the full %B (body and trailers) of every local commit in origin/<Branch>..HEAD.
# v1.11.0 (dirty-worktree result): the dirty-worktree result of git-sync-upload-ahead comes after verify-published, so it carries verified=true, published_sha and local_aligned=false; git update-index -q --refresh runs before both status --porcelain checks so a stale index stat is not reported as dirty.
# v1.8.0 (failures in the queue sheet): git-sync-upload-ahead records the failures the backend leaves no row for (pre-checks before the backend
# call, local alignment after the backend row is OK) with the backend's record-note -Result FAIL:<CODE>; a record failure is only a WARN.
# Unified agent CLI for general local file operations on this machine.
# Split out of synology-git-tools.ps1 (v0.2.0): git-* and todo-* actions are dropped --
# use synology-git-backend.ps1 directly for git-*, and script-steward.ps1 for todo-*.
# Boundary: synology-git-backend.ps1 owns git/ssh-backed mutations against the NAS git
# repos; this script owns local file manipulation and any plain (non-git) file transfer,
# including to NAS network shares, delegating to the backend only when a step needs a
# git-tracked remote path (see skills-delete below). The two collaborate but don't
# duplicate each other's scope.
# skills-delete no longer shells out to raw ssh git rm/commit/push (see below); the other
# five skills-* actions keep the same skillsManagerPath delegation as their predecessor.
#
# v1.2.0 (guarded-replace): new all-or-nothing batch literal-replace action. Added after a
#   bare-sed batch replace (no hit-count check, no /g flag) silently corrupted unrelated
#   historical-narrative lines in a STATE.md that happened to share literal substrings with
#   the index lines actually meant to change. guarded-replace validates every rule's actual
#   hit count against its expected count before applying ANY of them -- any mismatch rejects
#   the whole batch with nothing written, closing that class of mistake for good.
#
# v1.3.0 (git-sync-* series): four new actions mechanizing the close-check-rumi step2
#   local-clone-vs-NAS sync classification and convergence that was previously done by
#   hand each run (see project/synology-agent-script-maintain/items/
#   todo-close-check-rumi-step2-sync-script-20261001.md). git-sync-status classifies a
#   repo's local clone against its NAS/origin leg (OK / LOCAL_AHEAD / LOCAL_BEHIND /
#   DIVERGED / DIRTY / NO_LOCAL_CLONE); git-sync-ff fast-forwards a LOCAL_BEHIND clone;
#   git-sync-test-merge trial-merges a DIVERGED clone without mutating real history and
#   auto-aligns only when the merge is both conflict-free and tree-identical to NAS;
#   git-sync-upload-ahead pushes a LOCAL_AHEAD clone's unique commits to the NAS via the
#   backend's sync-upload-ahead action and then aligns the local clone onto the result.
#   All four preserve pre-existing history under a timestamped backup/pre-sync-<ts>
#   branch before any checkout -B realignment -- nothing is ever force-discarded.
#
# v1.3.2 (archive-move cwd-lock guard): archive-move now fails fast with a clear
#   diagnostic when the calling process's cwd is inside (or equal to) -LocalPath,
#   instead of letting Remove-Item surface an opaque .NET "item in use" exception
#   after the compress/copy/hash work already ran (see project/
#   synology-agent-script-maintain/items/todo-archive-move-cwd-lock-20261002.md).
#
# v1.5.0 (git-sync-branches): new action making every branch (or the -Branches list) the same SHA on the local clone,
#   the NAS tree and upstream, never forced: clone <-> NAS through the clone's origin, NAS <-> upstream through the
#   backend's push-branch (v2.29.0); branches whose tips diverged, are checked out behind, or are refused upstream are
#   reported per branch and the action exits 1. Output: one JSON line with per-branch shas, missing_count and
#   mismatch_count (git-fix Part A step 9 needs both 0) and stale_tracking (report only).
#
# v1.7.1 (binary-safe upload): git-sync-upload-ahead uploads a blob that holds a NUL byte or is not valid UTF-8 byte for byte;
#   only text blobs get the CR/CRLF->LF and trailing-LF normalization (PNG/exe used to be corrupted).
# v1.7.0 (branch convergence): git-delete-branches [-Bundle] ends a branch on all three layers, never forced (tips must agree,
#   not checked out, never master/main); -Bundle first saves a restore-verified git bundle on the NAS (backend bundle-branch
#   v2.31.0) and deletes only branches that were BUNDLED. git-sync-upload-ahead no longer opens backup/pre-sync-* or
#   backup/pre-rebase-* branches: it already refuses when the clone holds commits or dirty files that are not part of the
#   upload, so only published content is ever aligned away. git-snapshot-backup stays the only route that opens a backup branch.
#
# v1.6.0 (git-fix without native ssh): git-archive-branches moves branches that will not be merged to archive/<b> on all
#   three layers (backend archive-branch v2.30.0, then the clone); git-snapshot-backup [-Align] backs up the clone's uncommitted
#   state to backup/pre-sync-<ts>-clone on the NAS and upstream before aligning; git-sync-branches -PruneStale deletes a stale
#   origin/X only when a local branch holds its tip or git cherry shows nothing unmerged, else restores local X and syncs it.
#
# v1.3.9 (git-sync-upload-ahead real upstream tip): before the upload the wrapper reads the real upstream tip from the NAS leg
#   (nas-rev-sync upstream_sha) and compares it with the base taken from origin/<branch>; a base that differs fails with
#   MAIN TREE LAGS UPSTREAM (remedy: merge-ff -BranchName origin/<branch>, then fetch origin) and nothing is uploaded; a tip that
#   cannot be read fails closed.
#
# v1.3.8 (git-sync-upload-ahead base commit): the backend call (always the force switch) now also passes -BaseCommit, the
#   origin/<branch> tip fetched just before and proven an ancestor of HEAD, so the backend (v2.22.0+) can refuse any file that
#   upstream changed after that commit. A backend older than v2.22.0 rejects the unknown parameter (fail closed).
#
# v1.3.7 (config backfill): Get-Config fills fields missing/null in an older config.json with the defaults (in memory
#   only; file not rewritten; empty string kept). archive-move with an empty destination now throws a message naming
#   archiveShareRoot and -DestShare instead of the opaque "LiteralPath is null" binding error.
#
# v1.3.6 (git-sync-upload-ahead -TempWorktree): new opt-in switch forwarded to the backend's sync-upload-ahead
#   -TempWorktree (publish via a throw-away detached worktree when the NAS main tree is dirty). Default unchanged.
#   The wrapper always passes -Force regardless (see v1.3.3).
#
# v1.3.5 (upload-ahead trailing blank lines): Do-GitSyncUploadAhead now reads the HEAD blob as raw bytes instead of
#   joining PowerShell output lines, so trailing blank lines are preserved (CRLF still normalized to LF).
#
# v1.3.4 (git-sync-status MSYS warning): Get-NasLeg now prints a one-line stderr warning (ASCII) when RemoteRoot is a
#   known Git Bash rewrite of a POSIX path (C:/Program Files/Git/..., msys64, cygwin) instead of silently reporting
#   NAS_UNREACHABLE; classification values and JSON output are unchanged; other non-POSIX values stay quiet (see
#   project/synology-agent-script-maintain/items/todo-git-sync-status-nonposix-remoteroot-silent-unreachable-20261007).
#
# v1.3.3 (git-sync-upload-ahead Force fix): git-sync-upload-ahead now always passes
#   -Force to the backend's sync-upload-ahead action. Without it the backend's
#   baseline guard refused every already-tracked file ("no baseline recorded"),
#   because the GUID staging path has no baseline. The guard is meaningless here
#   (content is a committed blob uploaded to a fresh staging path), so an ancestor
#   check replaces it: origin/<branch> must be an ancestor of HEAD, otherwise the
#   action refuses (DIVERGED) before any backend call and asks the caller to merge
#   first (see project/synology-agent-script-maintain/items/
#   todo-git-sync-upload-ahead-force-not-forwarded-20261006.md).
#
# Actions:
#   describe
#   skills-drift      [-JsonOut]
#   skills-sync-folder -Name
#   skills-add         -Name [-Kind]
#   skills-delete      -Name [-Force]
#   skills-init        [-ConfigPath]
#   skills-show-config
#   memory-read    -FileName
#   memory-write   -FileName -LocalFile
#   memory-list
#   memory-find    -Pattern
#   memory-update-index -Slug -Line
#   archive-move   -LocalPath [-DestShare]
#   executions-audit [-ExecutionsDir] [-Archive [-DestShare]]
#   guarded-replace -LocalFile [-RulesJson | -RulesFile]
#   git-sync-status    -RepoName -ClonePath -RemoteRoot -Branch [-JsonOut]
#   git-sync-ff        -RepoName -ClonePath -Branch
#   git-sync-test-merge -RepoName -ClonePath -Branch
#   git-sync-upload-ahead -RepoName -ClonePath -RemoteRoot -Branch [-TempWorktree]
#   git-sync-branches  -RepoName -ClonePath -RemoteRoot [-Branches a,b] [-PruneStale] [-Branch <base, default master>]
#   git-archive-branches -RepoName -ClonePath -RemoteRoot -Branches a,b
#   git-snapshot-backup  -RepoName -ClonePath -RemoteRoot [-Align]
#   git-delete-branches  -RepoName -ClonePath -RemoteRoot -Branches a,b [-Bundle]
#   py3-shim-install   [-ShimDir <dir>] [-PythonHome <dir>] [-AddToBashrc [-BashrcPath <file>]]
#                      installs bash shims python3 and python (PYTHONHOME, PYTHONUTF8, /c/... arg conversion) for Git Bash
#   git-fix-final-check [-Repos a,b] [-CloneRoot <dir>] [-RemoteBase <posix dir, default /home/jenkins>] [-Branch <base, default master>]
#                      one-call three-layer summary per repo (default: agent-framework, agent-knowledge, agent-workspace, agent-space-rumi)

param(
    [Parameter(Mandatory)]
    [ValidateSet(
        'describe',
        'skills-drift','skills-sync-folder','skills-add','skills-delete','skills-init','skills-show-config',
        'memory-read','memory-write','memory-list','memory-find','memory-update-index',
        'archive-move','executions-audit','guarded-replace',
        'git-sync-status','git-sync-ff','git-sync-test-merge','git-sync-upload-ahead','git-sync-branches',
        'git-archive-branches','git-snapshot-backup','git-delete-branches',
        'py3-shim-install','git-fix-final-check'
    )]
    [string]$Action,

    # common remote params (used by skills-delete via Invoke-Backend)
    [string]$RemotePath,
    [string]$LocalFile,
    [string]$Message,

    # skills-* params
    [string]$Name,
    [ValidateSet('functional','knowledge','project')]
    [string]$Kind = 'functional',
    [switch]$Force,
    [switch]$TempWorktree,
    [switch]$Align,
    [switch]$Bundle,
    [switch]$PruneStale,
    [string]$JsonOut,

    # memory-* params
    [string]$FileName,
    [string]$Pattern,
    [string]$Slug,
    [string]$Line,

    # archive-move params
    [string]$LocalPath,
    [string]$DestShare,

    # executions-audit params
    [string]$ExecutionsDir,
    [switch]$Archive,
    # guarded-replace params (inline JSON or a JSON file -- both accepted so a caller
    # with a short rule set is never forced to write a scratch file just to pass it in)
    [string]$RulesJson,
    [string]$RulesFile,

    # py3-shim-install params
    [string]$ShimDir,
    [string]$PythonHome,
    [switch]$AddToBashrc,
    [string]$BashrcPath,

    # git-sync-status params
    [string]$RepoName,
    [string]$ClonePath,
    [string]$RemoteRoot,
    [string]$Branch,
    [string]$Branches,

    # git-fix-final-check params
    [string]$Repos,
    [string]$CloneRoot,
    [string]$RemoteBase,

    # config override
    [string]$ConfigPath
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding          = [System.Text.Encoding]::UTF8

# -- config -------------------------------------------------------------------

function Get-DefaultConfigPath {
    $base = if ($env:APPDATA -and (Test-Path $env:APPDATA)) { $env:APPDATA } else { $PSScriptRoot }
    return Join-Path $base 'synology-agent-script\config.json'
}

function New-DefaultConfig {
    return [ordered]@{
        remoteHost              = 'rumi725p.synology.me'
        port                    = 23231
        sshUser                 = 'root'
        sshKey                  = "$env:USERPROFILE\.ssh\id_ed25519"
        remoteRoot              = '/home/jenkins/claude-skills'
        remoteSkillsPrefix      = '03-skills'
        localSkillsDir          = "$env:USERPROFILE\.claude\skills"
        synologyGitBackendPath  = "$env:USERPROFILE\.claude\skills\synology-git-backend\synology-git-backend.ps1"
        skillsManagerPath       = 'C:\ClaudeCode\work-script\skills-manager\skills-manager.ps1'
        archiveShareRoot        = '\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp'
    }
}

function Get-Config {
    param([string]$Path)
    $target = if ($Path) { $Path } else { Get-DefaultConfigPath }
    if (-not (Test-Path $target)) {
        $dir = Split-Path $target -Parent
        if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
        $cfg = New-DefaultConfig
        [IO.File]::WriteAllText($target, ($cfg | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
    }
    $cfg = [string]([IO.File]::ReadAllText($target, [Text.Encoding]::UTF8)) | ConvertFrom-Json
    # An older config.json may lack fields added in later versions (e.g. archiveShareRoot).
    # Backfill missing/null ones with the defaults in memory only -- the user's file is not
    # rewritten. An empty-string value is a deliberate setting and is kept as-is.
    $defaults = New-DefaultConfig
    foreach ($k in $defaults.Keys) {
        $prop = $cfg.PSObject.Properties[$k]
        if (-not $prop) {
            $cfg | Add-Member -NotePropertyName $k -NotePropertyValue $defaults[$k]
        } elseif ($null -eq $prop.Value) {
            $cfg.$k = $defaults[$k]
        }
    }
    return $cfg
}

# -- backend helper -------------------------------------------------------------

function Invoke-Backend {
    # Param name must not be $Args -- that shadows PowerShell's reserved automatic $args
    # variable, which breaks positional hashtable splatting at bind time (every call site
    # passes @{ ... } positionally). See personal wiki `args-param-name-collision`
    # (synology-git-tools KNOWLEDGE.md retired 2026-09-06, migrated to
    # 00-SNQ-wiki-Rumi/inbox/session-20260906-synology-git-tools-knowledge-retire.md).
    param([hashtable]$BackendArgs)
    $cfg = Get-Config -Path $ConfigPath
    $sgb = $cfg.synologyGitBackendPath
    if (-not (Test-Path $sgb)) { throw "synologyGitBackendPath not found: $sgb" }
    # Merge (not splat-both) so callers can override any identity default --
    # e.g. a per-repo RemoteRoot -- without PowerShell rejecting the call for
    # binding the same parameter twice via two splatted hashtables.
    $merged = @{
        RemoteHost = $cfg.remoteHost
        Port       = $cfg.port
        SshUser    = $cfg.sshUser
        SshKey     = $cfg.sshKey
        RemoteRoot = $cfg.remoteRoot
    }
    foreach ($k in $BackendArgs.Keys) { $merged[$k] = $BackendArgs[$k] }
    $backendOut = & $sgb @merged
    $backendExit = $LASTEXITCODE
    if ($backendExit -ne 0) {
        # v1.4.0: the refusal text of the backend (for example a merge-ff refused on a dirty main tree) is the reason the caller reports.
        $why = (@($backendOut) | ForEach-Object { "$_" } | Where-Object { $_.Trim() -ne '' }) -join ' | '
        if ($why.Length -gt 600) { $why = $why.Substring(0, 600) + '...' }
        $suffix = if ($why) { ": $why" } else { '' }
        throw "synology-git-backend failed (exit $backendExit)$suffix"
    }
    $backendOut
}

function Write-FailRecord {
    # v1.8.0: a failure the backend leaves no queue row for (a pre-check before the backend call, or the local alignment after the
    # backend row already says OK) is recorded in the git queue sheet as FAIL:<CODE> through the backend's record-note -Result.
    # A record failure never changes the original result: it is shown as a WARN line only.
    param([string]$Code, [string]$Summary, [string]$Detail)
    # v1.13.0: the Summary ends with the failure reason (the text after 'reason: ' in Detail, cut to 160 characters)
    if ($Detail -match 'reason: (.*)$') { $why = $Matches[1]; if ($why.Length -gt 160) { $why = $why.Substring(0, 160) }; $Summary = "${Summary}: $why" }
    try {
        Invoke-Backend @{ Action = 'record-note'; RemoteRoot = $RemoteRoot; Summary = $Summary; Detail = $Detail; Result = "FAIL:$Code" } | Out-Null
    } catch {
        Write-Warning "git queue sheet record failed (FAIL:$Code): $($_.Exception.Message)"
    }
}

function Get-FailDetail {
    # v1.13.0: the queue sheet record carries the branch, the commits and the blocking or conflicting files besides the reason.
    param([string]$Message, [string[]]$Files, [string]$Published)
    $head = ''; $tip = ''
    try {
        $h = [string]((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', 'HEAD')).Out | Select-Object -Last 1)
        $t = [string]((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', "origin/$Branch")).Out | Select-Object -Last 1)
        if ($h -match '^[0-9a-f]{40}$') { $head = $h }
        if ($t -match '^[0-9a-f]{40}$') { $tip = $t }
    } catch { }
    $f = if (@($Files).Count -gt 0) { (@($Files) -join ', ') } else { '(none)' }
    return "branch=$Branch; head=$head; origin_tip=$tip; published=$Published; files=$f; reason: $Message"
}

function Stop-UploadPrecheck {
    param([string]$Code, [string]$Message, [string[]]$Files)
    Write-FailRecord -Code $Code -Summary "git-sync-upload-ahead $RepoName ($Branch) precheck failed" -Detail (Get-FailDetail -Message $Message -Files $Files -Published '')
    throw $Message
}

# -- memory helpers ---------------------------------------------------------------

function Get-MemoryDir {
    param([string]$SearchFile)
    $root = Join-Path $env:USERPROFILE '.claude\projects'
    if (-not (Test-Path $root)) { throw "MEMORY root not found: $root" }
    foreach ($p in (Get-ChildItem $root -Directory -ErrorAction SilentlyContinue)) {
        $candidate = Join-Path $p.FullName "memory\$SearchFile"
        if (Test-Path $candidate) { return (Join-Path $p.FullName 'memory') }
    }
    throw "Cannot find '$SearchFile' under $root"
}

function Get-AnyMemoryDir {
    $root = Join-Path $env:USERPROFILE '.claude\projects'
    $hit = Get-ChildItem $root -Recurse -File -Filter 'MEMORY.md' -ErrorAction SilentlyContinue |
           Select-Object -First 1
    if (-not $hit) { throw "MEMORY.md not found under $root" }
    return $hit.DirectoryName
}

# -- skills-* actions (delegate to skills-manager.ps1, except skills-delete) --------

function Invoke-SkillsManager {
    param([hashtable]$ExtraArgs)
    $cfg = Get-Config -Path $ConfigPath
    $sm = $cfg.skillsManagerPath
    if (-not (Test-Path $sm)) { throw "skillsManagerPath not found: $sm" }
    $psArgs = @($sm) + ($ExtraArgs.GetEnumerator() | ForEach-Object {
        $k = '-' + $_.Key
        if ($_.Value -is [bool] -and $_.Value) { $k }
        elseif ($_.Value -is [bool]) { }
        elseif ($_.Value) { $k; $_.Value }
    })
    & powershell.exe -NoProfile -File @psArgs
    if ($LASTEXITCODE -ne 0) { throw "skills-manager.ps1 failed (exit $LASTEXITCODE)" }
}

function Do-SkillsDrift {
    $args = @{ Action='drift' }
    if ($JsonOut) { $args['JsonOut'] = $JsonOut }
    Invoke-SkillsManager $args
}

function Do-SkillsSyncFolder {
    Invoke-SkillsManager @{ Action='sync-folder'; Name=$Name }
}

function Do-SkillsAdd {
    $args = @{ Action='add'; Name=$Name }
    if ($Kind) { $args['Kind'] = $Kind }
    Invoke-SkillsManager $args
}

function Find-RemoteSkillPath {
    # Locates 03-skills/<bucket>/<Name>/ by probing each top-level bucket -- there is no
    # single canonical bucket, so this walks TAXONOMY's known buckets under remoteSkillsPrefix.
    param([string]$Name, $Cfg)
    $prefix = $Cfg.remoteSkillsPrefix
    $bucketsOut = Invoke-Backend @{ Action = 'list'; RemotePath = $prefix }
    $buckets = @($bucketsOut | Where-Object { $_ -match '/$' } | ForEach-Object { $_.TrimEnd('/') })
    foreach ($b in $buckets) {
        $candidate = "$prefix/$b/$Name"
        try {
            $listing = Invoke-Backend @{ Action = 'list'; RemotePath = $candidate }
            if ($listing) { return $candidate }
        } catch { continue }
    }
    throw "Cannot locate remote skill '$Name' under any bucket of $prefix"
}

function Do-SkillsDelete {
    # Archive flow: remote tar.gz to 08-archive/skill/, original path removed, committed,
    # pushed -- through synology-git-backend.ps1's write + remove-commit actions. The two
    # ssh/scp calls below (tar creation on remote, transient temp-file cleanup) are NOT git
    # mutations -- they only touch a scratch file under /tmp on the remote host, so they
    # stay outside the backend's mutex-locked path deliberately (nothing there needs
    # serializing against concurrent sessions).
    #
    # v2 (2026-09-07, see
    # 07-plans/skills-delete-atomic-remove-commit/skills-delete-atomic-remove-commit.md):
    # the working-tree mutation used to be three independent mutating backend calls
    # (write, then remove, then publish), each acquiring/releasing the remote-mutex on its
    # own. A process interrupted between remove and publish left the remote working tree
    # with the original path already deleted on disk but never committed -- an
    # inconsistent, unrecoverable intermediate state. remove-commit collapses the
    # remove+publish pair into a single call that holds the lock for the whole
    # "confirm/rm/add/commit/push" sequence, closing that window. write (archive upload)
    # stays a separate, independent call -- see Decision Record D2 in the Contract above:
    # if write succeeds but remove-commit is never reached, the leftover state is just an
    # uncommitted archive file with the original path still intact, which is safe and
    # retryable (a re-run of skills-delete uploads the same archive again with -Force and
    # remove-commit folds both into one commit), unlike the old remove/publish gap.
    $cfg = Get-Config -Path $ConfigPath
    $remotePath = Find-RemoteSkillPath -Name $Name -Cfg $cfg
    $dateStamp = (Get-Date).ToUniversalTime().ToString('yyyyMMdd')
    $archiveRemotePath = "08-archive/skill/$Name-archived-$dateStamp.tar.gz"

    $sshTarget = "$($cfg.sshUser)@$($cfg.remoteHost)"
    $remoteTarPath = "/tmp/$Name-archive-$([Guid]::NewGuid().ToString('N')).tar.gz"
    $parentDir = ($remotePath -split '/')[0..(($remotePath -split '/').Count - 2)] -join '/'
    $leafName = ($remotePath -split '/')[-1]

    & ssh -p $cfg.port -i $cfg.sshKey $sshTarget "cd $($cfg.remoteRoot) && tar czf '$remoteTarPath' -C '$parentDir' '$leafName'"
    if ($LASTEXITCODE -ne 0) { throw "remote tar failed for $remotePath" }

    $tmpTar = [IO.Path]::Combine([IO.Path]::GetTempPath(), "$Name-archive-$([Guid]::NewGuid().ToString('N')).tar.gz")
    & scp -P $cfg.port -i $cfg.sshKey "${sshTarget}:$remoteTarPath" $tmpTar
    if ($LASTEXITCODE -ne 0) { throw "scp download of remote tar failed" }
    & ssh -p $cfg.port -i $cfg.sshKey $sshTarget "rm -f '$remoteTarPath'"

    Invoke-Backend @{ Action = 'write'; RemotePath = $archiveRemotePath; LocalFile = $tmpTar; Force = $true }
    Remove-Item $tmpTar -ErrorAction SilentlyContinue

    $commitMsg = "archive: $Name -> $archiveRemotePath"
    Invoke-Backend @{ Action = 'remove-commit'; RemotePath = $remotePath; Paths = $archiveRemotePath; Message = $commitMsg }

    $localPath = Join-Path $cfg.localSkillsDir $Name
    $localDeleted = $false
    if (Test-Path $localPath) { Remove-Item $localPath -Recurse -Force; $localDeleted = $true }

    Write-Output "OK skills-delete: $Name archived to $archiveRemotePath; $remotePath removed from remote; local copy $(if ($localDeleted) {'deleted'} else {'was not present'})"
}

function Do-SkillsInit {
    $args = @{ Action='init' }
    if ($ConfigPath) { $args['ConfigPath'] = $ConfigPath }
    Invoke-SkillsManager $args
}

function Do-SkillsShowConfig {
    Invoke-SkillsManager @{ Action='show-config' }
}

# -- memory-* actions ----------------------------------------------------------------

function Do-MemoryRead {
    $dir = Get-MemoryDir -SearchFile $FileName
    $path = Join-Path $dir $FileName
    Write-Output ([IO.File]::ReadAllText($path, [Text.Encoding]::UTF8))
}

function Do-MemoryWrite {
    $dir = try { Get-MemoryDir -SearchFile $FileName } catch {
        # File doesn't exist yet -- use first project's memory dir
        $root = Join-Path $env:USERPROFILE '.claude\projects'
        $firstProject = Get-ChildItem $root -Directory -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $firstProject) { throw "No project directory found under ~/.claude/projects/" }
        Join-Path $firstProject.FullName 'memory'
    }
    $dest = Join-Path $dir $FileName
    [IO.File]::Copy($LocalFile, $dest, $true)
    Write-Host "Written: $dest"
}

function Do-MemoryList {
    $dir = Get-AnyMemoryDir
    Get-ChildItem $dir -File | Select-Object -ExpandProperty Name | Sort-Object
}

function Do-MemoryFind {
    $root = Join-Path $env:USERPROFILE '.claude\projects'
    $hits = Get-ChildItem $root -Recurse -File -ErrorAction SilentlyContinue |
            Where-Object { $_.DirectoryName -match '\\memory$' } |
            Where-Object {
                try { [IO.File]::ReadAllText($_.FullName, [Text.Encoding]::UTF8) -match $Pattern }
                catch { $false }
            }
    $hits | Select-Object -ExpandProperty FullName
}

function Do-MemoryUpdateIndex {
    $dir = Get-AnyMemoryDir
    $indexPath = Join-Path $dir 'MEMORY.md'
    if (-not (Test-Path $indexPath)) { throw "MEMORY.md not found at $indexPath" }
    $lines = [IO.File]::ReadAllLines($indexPath, [Text.Encoding]::UTF8)
    $pattern = '\[' + [regex]::Escape($Slug) + '\]'
    $found = $false
    for ($i = 0; $i -lt $lines.Length; $i++) {
        if ($lines[$i] -match $pattern) {
            $lines[$i] = $Line
            $found = $true
            break
        }
    }
    if (-not $found) {
        $list = [System.Collections.Generic.List[string]]$lines
        $list.Add($Line)
        $lines = $list.ToArray()
    }
    [IO.File]::WriteAllLines($indexPath, $lines, [Text.UTF8Encoding]::new($false))
    Write-Host "MEMORY.md updated (slug: $Slug)"
}

# -- archive-move action (local folder -> NAS network share, plain file copy) --------

function Test-CwdInsideTargetPath {
    # Pure path comparison, no filesystem mutation -- independently unit-testable.
    # Any process (including the invoking shell itself) whose cwd equals or sits inside
    # TargetPath holds an implicit Windows handle on that directory tree, which later
    # makes Remove-Item -Recurse -Force fail with an opaque "item in use" .NET exception.
    param([Parameter(Mandatory)][string]$TargetPath)
    $target = (Resolve-Path -LiteralPath $TargetPath).Path.TrimEnd('\')
    $cwd = (Get-Location).Path.TrimEnd('\')
    if ($cwd.Equals($target, [StringComparison]::OrdinalIgnoreCase)) { return $true }
    return $cwd.StartsWith("$target\", [StringComparison]::OrdinalIgnoreCase)
}

function Do-ArchiveMove {
    # Single "move" action: compress -> copy to share -> verify SHA256 -> delete local
    # original + local zip. Only on a verified hash match does it delete anything; on
    # mismatch it throws and leaves both the original folder and the local zip in place.
    # Deliberately not split into "this script archives / user deletes by hand" -- a
    # user-directed single "move" should complete as one call. No synology-git-backend.ps1
    # involvement: the destination is a plain UNC network share, not a git-tracked path.
    if (-not (Test-Path -LiteralPath $LocalPath -PathType Container)) {
        throw "LocalPath not found or not a directory: $LocalPath"
    }
    if (Test-CwdInsideTargetPath -TargetPath $LocalPath) {
        throw "Current working directory is inside or equal to LocalPath ($LocalPath); Windows holds an implicit file handle on it from the calling process, which would make the later Remove-Item fail with an opaque 'item in use' error. cd out of $LocalPath (e.g. to its parent directory) and retry."
    }
    $cfg = Get-Config -Path $ConfigPath
    $destRoot = if ($DestShare) { $DestShare } else { $cfg.archiveShareRoot }
    if ([string]::IsNullOrWhiteSpace($destRoot)) {
        throw "No archive destination: config 'archiveShareRoot' is empty and -DestShare was not given. Set archiveShareRoot in the config file or pass -DestShare <path>."
    }
    if (-not (Test-Path -LiteralPath $destRoot)) {
        throw "Destination share not reachable: $destRoot"
    }

    $leaf = Split-Path $LocalPath -Leaf
    $parent = Split-Path $LocalPath -Parent
    $zipPath = Join-Path $parent "$leaf.zip"
    if (Test-Path -LiteralPath $zipPath) { Remove-Item -LiteralPath $zipPath -Force }
    Compress-Archive -Path $LocalPath -DestinationPath $zipPath -CompressionLevel Optimal

    $destZip = Join-Path $destRoot "$leaf.zip"
    Copy-Item -LiteralPath $zipPath -Destination $destZip -Force

    $srcHash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash
    $dstHash = (Get-FileHash -LiteralPath $destZip -Algorithm SHA256).Hash
    if ($srcHash -ne $dstHash) {
        throw "Hash mismatch after copy (src=$srcHash dst=$dstHash) -- local original and local zip NOT removed; left in place at $LocalPath and $zipPath for inspection"
    }

    Remove-Item -LiteralPath $LocalPath -Recurse -Force
    Remove-Item -LiteralPath $zipPath -Force

    Write-Output "OK archive-move: $LocalPath -> $destZip (SHA256 $srcHash); local original folder and local zip removed"
}

# executions-audit begin
function Do-ExecutionsAudit {
    # List (default) the executions artifact directories whose name is the execution_id of a
    # COMPLETE record in _audit.log (depth 1 or 2 under -ExecutionsDir). With -Archive each
    # candidate goes through Do-ArchiveMove only (zip + SHA256-verified copy to the share);
    # this action never removes anything by itself. An existing destination zip is never
    # overwritten: the candidate is reported as SKIP-EXISTS and left in place.
    $dir = if ($ExecutionsDir) { $ExecutionsDir } else { Join-Path $env:USERPROFILE '.claude\executions' }
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) {
        throw "executions-audit: executions dir not found: $dir"
    }
    $logPath = Join-Path $dir '_audit.log'
    if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
        throw "executions-audit: _audit.log not found in: $dir"
    }
    $ids = @{}
    foreach ($ln in [System.IO.File]::ReadAllLines($logPath)) {
        $cols = $ln -split "`t"
        if ($cols.Count -ge 3 -and $cols[2] -eq 'COMPLETE' -and $cols[1]) { $ids[$cols[1]] = $true }
    }
    $cands = New-Object System.Collections.Generic.List[string]
    foreach ($d1 in @(Get-ChildItem -LiteralPath $dir -Directory)) {
        if ($ids.ContainsKey($d1.Name)) { $cands.Add($d1.FullName) }
        foreach ($d2 in @(Get-ChildItem -LiteralPath $d1.FullName -Directory)) {
            if ($ids.ContainsKey($d2.Name)) { $cands.Add($d2.FullName) }
        }
    }
    foreach ($c in $cands) { Write-Output "CANDIDATE $c" }
    $archived = 0; $skipped = 0
    if ($Archive) {
        $cfg = Get-Config -Path $ConfigPath
        $root = if ($DestShare) { $DestShare } else { $cfg.archiveShareRoot }
        if ([string]::IsNullOrWhiteSpace($root)) {
            throw "executions-audit: no archive destination: pass -DestShare or set archiveShareRoot in the config"
        }
        foreach ($c in $cands) {
            $parentName = Split-Path (Split-Path $c -Parent) -Leaf
            $sub = Join-Path $root $parentName
            $zip = Join-Path $sub ((Split-Path $c -Leaf) + '.zip')
            if (Test-Path -LiteralPath $zip) {
                Write-Output "SKIP-EXISTS $c"
                $skipped++
                continue
            }
            New-Item -ItemType Directory -Path $sub -Force | Out-Null
            $script:LocalPath = $c
            $script:DestShare = $sub
            Do-ArchiveMove | Out-Null
            $archived++
        }
        Write-Output "EXECUTIONS-AUDIT complete=$($ids.Count) candidates=$($cands.Count) archived=$archived skipped=$skipped"
    } else {
        Write-Output "EXECUTIONS-AUDIT complete=$($ids.Count) candidates=$($cands.Count)"
    }
}
# executions-audit end

# -- guarded-replace action (all-or-nothing literal batch replace) ------------------

function Do-GuardedReplace {
    # Rules are literal (non-regex) find/replace with a required expected hit count.
    # Every rule's ACTUAL hit count is checked against its expected count BEFORE any
    # rule is applied; a single mismatch rejects the entire batch with nothing written.
    # This closes the class of mistake a bare global sed/regex replace invites: a
    # literal string that carries two different semantics in the same file (e.g. a
    # current index entry vs. an unrelated historical narrative reference) silently
    # gets touched in both places because nothing ever checked how many places matched.
    if (-not $LocalFile) { throw "guarded-replace requires -LocalFile" }
    if (-not (Test-Path -LiteralPath $LocalFile -PathType Leaf)) {
        throw "LocalFile not found: $LocalFile"
    }
    if (-not $RulesJson -and -not $RulesFile) {
        throw "guarded-replace requires either -RulesJson (inline) or -RulesFile (path to a JSON rules file)"
    }

    $rulesText = if ($RulesJson) {
        $RulesJson
    } else {
        if (-not (Test-Path -LiteralPath $RulesFile -PathType Leaf)) { throw "RulesFile not found: $RulesFile" }
        [IO.File]::ReadAllText($RulesFile, [Text.Encoding]::UTF8)
    }

    # NOTE: must call ConvertFrom-Json with -InputObject, NOT piped ($rulesText | ConvertFrom-Json).
    # The piped form was observed (2026-10-02, this action's own smoke test) to hand back a
    # multi-element JSON array as a single un-enumerated pipeline object, so a later @() wrap
    # produced a 1-element array whose only element was itself the real array -- $rules.Count
    # read 1 regardless of the actual rule count, and property access on that mis-wrapped
    # element silently space-joined values across rules. Calling with -InputObject avoids
    # whatever pipeline-enumeration path causes that and returns a properly countable array.
    $parsedRules = ConvertFrom-Json -InputObject $rulesText
    $rules = @($parsedRules)
    if ($rules.Count -eq 0) { throw "No rules parsed -- expected a JSON array of {Find, Replace, Count} objects" }

    $content = [IO.File]::ReadAllText($LocalFile, [Text.Encoding]::UTF8)

    $mismatches = [System.Collections.Generic.List[string]]::new()
    foreach ($rule in $rules) {
        if (-not $rule.Find) { throw "Each rule needs a non-empty 'Find' field" }
        if ($null -eq $rule.Count) { throw "Each rule needs an integer 'Count' field (the expected hit count)" }
        $actual = ([regex]::Matches($content, [regex]::Escape([string]$rule.Find))).Count
        $expected = [int]$rule.Count
        if ($actual -ne $expected) {
            $mismatches.Add("Find='$($rule.Find)' expected=$expected actual=$actual")
        }
    }

    if ($mismatches.Count -gt 0) {
        Write-Output "REJECTED guarded-replace: $($mismatches.Count) of $($rules.Count) rule(s) have a hit-count mismatch -- no changes applied (all-or-nothing):"
        foreach ($m in $mismatches) { Write-Output "  - $m" }
        exit 1
    }

    foreach ($rule in $rules) {
        $content = $content.Replace([string]$rule.Find, [string]$rule.Replace)
    }

    [IO.File]::WriteAllText($LocalFile, $content, [Text.UTF8Encoding]::new($false))
    Write-Output "OK guarded-replace: $($rules.Count) rule(s) applied to $LocalFile (all hit-counts matched expectations)"
}


# -- git-sync-status action ---------------------------------------------------------

function Get-LocalGitLeg {
    # Local-clone-vs-NAS leg: pure local git ops against ClonePath (its 'origin'
    # remote is expected to point at the NAS working tree). When ClonePath has
    # no usable clone, reports that condition instead of throwing.
    param([string]$ClonePath, [string]$Branch)

    if (-not $ClonePath -or -not (Test-Path (Join-Path $ClonePath '.git'))) {
        return [ordered]@{
            has_clone   = $false
            dirty       = $false
            dirty_files = @()
            head_sha    = ''
            ahead       = 0
            behind      = 0
        }
    }

    Push-Location $ClonePath
    try {
        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try { & git fetch -q origin $Branch 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }

        $statusLines = @(& git status --porcelain | Where-Object { $_ -ne '' })
        $headSha = (& git rev-parse HEAD | Select-Object -Last 1)
        $countLine = (& git rev-list --left-right --count 'HEAD...FETCH_HEAD' | Select-Object -Last 1)
        $ahead = 0; $behind = 0
        if ($countLine -match '^(\d+)\s+(\d+)$') {
            $ahead  = [int]$Matches[1]
            $behind = [int]$Matches[2]
        }

        return [ordered]@{
            has_clone   = $true
            dirty       = ($statusLines.Count -gt 0)
            dirty_files = $statusLines
            head_sha    = $headSha
            ahead       = $ahead
            behind      = $behind
        }
    } finally { Pop-Location }
}

function Restore-MsysRemoteRoot {
    # v1.12.0: Git Bash (MSYS) rewrites a leading-slash argument such as /home/jenkins/x into <install root>/home/jenkins/x
    # (C:/Program Files/Git/home/jenkins/x). When the value is one of the known install roots followed by /home/, the install
    # root is stripped, the POSIX path is returned and an ASCII NOTE goes to stderr; nothing aborts and the NAS leg still runs.
    # Every other value (not followed by /home/, Windows fixture paths, empty, relative, UNC, already POSIX) is returned unchanged.
    param([string]$RemoteRoot)
    if (-not $RemoteRoot) { return $RemoteRoot }
    $m = [regex]::Match($RemoteRoot, '(?i)^[A-Za-z]:[\\/](Program Files( \(x86\))?[\\/]Git|Git|msys64|msys2|cygwin64|cygwin)(?=[\\/]home[\\/])')
    if (-not $m.Success) { return $RemoteRoot }
    $restored = $RemoteRoot.Substring($m.Length).Replace('\', '/')
    [Console]::Error.WriteLine("git-sync: NOTE RemoteRoot '$RemoteRoot' was rewritten by Git Bash; restored to '$restored'. Set MSYS_NO_PATHCONV=1 or pass a leading '//' to avoid the rewrite.")
    return $restored
}

function Get-NasLeg {
    # NAS leg via synology-git-backend.ps1's nas-rev-sync action (single SSH round
    # trip). RemoteRoot must be a POSIX path on the remote host (nas-rev-sync runs
    # `cd $RemoteRoot` on Linux) -- a non-POSIX RemoteRoot (e.g. a local Windows test
    # fixture path) short-circuits without attempting SSH, so local-only tests of
    # the local-clone leg never depend on network reachability. Any other failure
    # (unreachable host, path not found) degrades to reachable=false rather than
    # throwing, so an unreachable NAS doesn't abort the whole classification.
    param([string]$RemoteRoot, [string]$Branch)

    $RemoteRoot = Restore-MsysRemoteRoot -RemoteRoot $RemoteRoot
    if (-not $RemoteRoot -or $RemoteRoot -notmatch '^/') {
        # Not silent for the known Git Bash (MSYS) rewrite of a POSIX path (v1.3.4): same output as an
        # unreachable NAS otherwise, which took several calls to diagnose. Other non-POSIX values
        # (local Windows test fixtures) stay quiet. stderr + ASCII so a JSON stdout is never polluted.
        if ($RemoteRoot -match '(?i)^[A-Za-z]:[\\/](Program Files( \(x86\))?[\\/]Git|Git|msys64|msys2|cygwin64|cygwin)[\\/]') {
            [Console]::Error.WriteLine("git-sync: RemoteRoot '$RemoteRoot' is not a POSIX path (Git Bash rewrote it); NAS leg skipped, reporting NAS_UNREACHABLE. Set MSYS_NO_PATHCONV=1 or pass a leading '//' (e.g. //home/jenkins/repo).")
        }
        return [ordered]@{ reachable = $false; dirty = $false; dirty_files = @(); head_sha = ''; upstream_sha = ''; ahead = 0; behind = 0 }
    }

    try {
        $raw = Invoke-Backend @{ Action = 'nas-rev-sync'; BranchName = $Branch; RemoteRoot = $RemoteRoot }
        $parsed = $raw | ConvertFrom-Json
        return [ordered]@{
            reachable   = $true
            dirty       = [bool]$parsed.dirty
            dirty_files = @($parsed.dirty_files)
            head_sha    = [string]$parsed.head_sha
            upstream_sha = [string]$parsed.upstream_sha
            ahead       = [int]$parsed.ahead
            behind      = [int]$parsed.behind
        }
    } catch {
        return [ordered]@{ reachable = $false; dirty = $false; dirty_files = @(); head_sha = ''; upstream_sha = ''; ahead = 0; behind = 0 }
    }
}

function Assert-UploadBaseIsRealTip {
    # v1.3.9: the upload base (-BaseCommit) comes from the local origin/<branch>. When the clone's origin is the NAS
    # main tree that ref is only the main tree's copy of upstream and can lag it, so the base is compared with the real
    # upstream tip the NAS leg reports (nas-rev-sync upstream_sha). A tip that cannot be obtained fails closed.
    param([string]$BaseCommit, [string]$Branch, $NasLeg)

    $unverifiable = [string]([char]0x4E0A) + [char]0x6E38 + [char]0x7121 + [char]0x6CD5 + [char]0x9A57 + [char]0x8B49
    $tip = if ($NasLeg -and $NasLeg.reachable) { [string]$NasLeg.upstream_sha } else { '' }
    if ($tip -notmatch '^[0-9a-f]{40}$') {
        Stop-UploadPrecheck 'UPSTREAM_TIP_UNVERIFIABLE' "git-sync-upload-ahead: $unverifiable -- the real upstream tip of $Branch could not be read from the NAS leg; nothing was uploaded."
    }
    if ($BaseCommit -eq $tip) { return }
    $mainHead = [string]$NasLeg.head_sha
    if ($mainHead -eq $tip) {
        Stop-UploadPrecheck 'UPLOAD_BASE_BEHIND' "git-sync-upload-ahead: origin/$Branch ($BaseCommit) is behind the real upstream tip $tip, which the NAS main tree already has; nothing was uploaded. Run git fetch origin, then retry."
    }
    $ahead = 0
    if ($NasLeg.Contains('ahead')) { $ahead = [int]$NasLeg.ahead }
    if ($ahead -gt 0) {
        Stop-UploadPrecheck 'NAS_NOT_PUSHED_TO_UPSTREAM' "git-sync-upload-ahead: NOT PUSHED TO UPSTREAM -- the NAS main tree holds commits the real upstream tip $tip does not; run verify-published on the main tree before uploading. Nothing was uploaded."
    }
    Stop-UploadPrecheck 'MAIN_TREE_LAGS_UPSTREAM' "git-sync-upload-ahead: MAIN TREE LAGS UPSTREAM -- origin/$Branch ($BaseCommit) is not the real upstream tip $tip. Run merge-ff -BranchName origin/$Branch, then git fetch origin and retry; nothing was uploaded."
}

function Get-SyncClassification {
    # Pure combinator, no I/O -- unit-testable directly (see tests/git-sync-status.tests.ps1
    # -Only six-way). Local leg's ahead/behind already measures local-vs-NAS directly
    # (Leg A fetches origin, which points at the NAS working tree), so it alone drives
    # the ahead/behind axis; the NAS leg contributes only its own dirty flag (DIRTY
    # takes precedence over ahead/behind, per item statement). NAS_UNREACHABLE is
    # checked after DIRTY (DIRTY still wins) and before the ahead/behind axis,
    # since that axis's correctness depends on NAS leg confirmation.
    param($Local, $Nas)

    if (-not $Local.has_clone) { return 'NO_LOCAL_CLONE' }
    if ($Local.dirty -or $Nas.dirty) { return 'DIRTY' }
    if (-not $Nas.reachable) { return 'NAS_UNREACHABLE' }
    if ($Local.ahead -gt 0 -and $Local.behind -gt 0) { return 'DIVERGED' }
    if ($Local.ahead -gt 0) { return 'LOCAL_AHEAD' }
    if ($Local.behind -gt 0) { return 'LOCAL_BEHIND' }
    return 'OK'
}

function Do-GitSyncStatus {
    if (-not $RepoName)   { throw "-RepoName required" }
    if (-not $ClonePath)  { throw "-ClonePath required" }
    if (-not $RemoteRoot) { throw "-RemoteRoot required" }
    if (-not $Branch)     { throw "-Branch required" }

    $localLeg = Get-LocalGitLeg -ClonePath $ClonePath -Branch $Branch
    $nasLeg = Get-NasLeg -RemoteRoot $RemoteRoot -Branch $Branch
    $classification = Get-SyncClassification -Local $localLeg -Nas $nasLeg

    $result = [ordered]@{
        repo_name      = $RepoName
        branch         = $Branch
        classification = $classification
        local          = $localLeg
        nas            = $nasLeg
    }

    if ($JsonOut) {
        Write-Output ($result | ConvertTo-Json -Compress -Depth 6)
    } else {
        Write-Output "=== git-sync-status: $RepoName ($Branch) ==="
        if (-not $localLeg.has_clone) {
            Write-Output "local clone: NOT FOUND at $ClonePath"
        } else {
            Write-Output "classification: $classification"
            Write-Output "local: dirty=$($localLeg.dirty) ahead=$($localLeg.ahead) behind=$($localLeg.behind) head=$($localLeg.head_sha)"
            Write-Output "nas:   reachable=$($nasLeg.reachable) dirty=$($nasLeg.dirty) head=$($nasLeg.head_sha)"
        }
    }
}

# -- git-sync-ff action -------------------------------------------------------------

function Do-GitSyncFf {
    # LOCAL_BEHIND convergence: fetch the NAS ref and fast-forward the local
    # branch onto it. --ff-only refuses (no-op, no repo mutation) when the
    # local side has diverged -- that refusal path is completed by item-002.
    if (-not $RepoName)  { throw "-RepoName required" }
    if (-not $ClonePath) { throw "-ClonePath required" }
    if (-not $Branch)    { throw "-Branch required" }

    Push-Location $ClonePath
    try {
        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try { & git fetch -q origin $Branch 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }

        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try { & git merge --ff-only FETCH_HEAD 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }

        if ($LASTEXITCODE -ne 0) {
            $statusLines = @(& git status --porcelain | Where-Object { $_ -ne '' })
            $localOnly   = @(& git log --oneline 'FETCH_HEAD..HEAD')
            $nasOnly     = @(& git log --oneline 'HEAD..FETCH_HEAD')
            $result = [ordered]@{
                ok                 = $false
                repo_name          = $RepoName
                branch             = $Branch
                reason             = 'not-fast-forwardable'
                status_porcelain   = $statusLines
                local_only_commits = $localOnly
                nas_only_commits   = $nasOnly
                message            = "fast-forward not possible for $RepoName ($Branch) -- local has diverged"
            }
            Write-Output ($result | ConvertTo-Json -Compress -Depth 5)
            return
        }

        $headSha = (& git rev-parse HEAD | Select-Object -Last 1)
        $result = [ordered]@{
            ok        = $true
            repo_name = $RepoName
            branch    = $Branch
            head_sha  = $headSha
            message   = "fast-forwarded $RepoName ($Branch) to $headSha"
        }
        Write-Output ($result | ConvertTo-Json -Compress)
    } finally { Pop-Location }
}

# -- shared backup-branch helper -----------------------------------------------------

function New-SyncBackupBranch {
    # Creates a timestamped backup/pre-sync-<yyyyMMdd-HHmmss> branch at -AtCommit
    # (preserving the pre-sync state under a recoverable name), then re-points
    # -Branch onto -TargetRef via checkout -B. Single reusable sequence -- callers
    # (git-sync-test-merge's align path, and future branches) must call this rather
    # than inlining the branch+checkout -B pair themselves.
    param(
        [Parameter(Mandatory)][string]$ClonePath,
        [Parameter(Mandatory)][string]$AtCommit,
        [Parameter(Mandatory)][string]$TargetRef,
        [Parameter(Mandatory)][string]$Branch
    )

    Push-Location $ClonePath
    try {
        $stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMdd-HHmmss')
        $backupBranch = "backup/pre-sync-$stamp"

        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try { & git branch $backupBranch $AtCommit 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
        if ($LASTEXITCODE -ne 0) { throw "New-SyncBackupBranch: failed to create backup branch $backupBranch at $AtCommit" }

        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try { & git checkout -q -B $Branch $TargetRef 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
        if ($LASTEXITCODE -ne 0) { throw "New-SyncBackupBranch: failed to checkout -B $Branch $TargetRef" }

        return [ordered]@{
            backup_branch = $backupBranch
            branch        = $Branch
            target_ref    = $TargetRef
            at_commit     = $AtCommit
        }
    } finally { Pop-Location }
}

# -- git-sync-test-merge action -------------------------------------------------------

function Do-GitSyncTestMerge {
    # DIVERGED recoverability probe: fetch the NAS ref and trial-merge it (no
    # commit, no fast-forward) to see what a real merge WOULD produce, without
    # touching the real history.
    #   - real content conflict               -> abort, report conflicted files +
    #                                             both-side commit summaries (item-003)
    #   - no conflict, merged tree == NAS tree -> abort, then back up + align onto
    #                                             the NAS ref via New-SyncBackupBranch (item-004)
    #   - no conflict, merged tree != NAS tree -> treat like a conflict: abort,
    #                                             stop-and-report, no auto-alignment (item-005)
    if (-not $RepoName)  { throw "-RepoName required" }
    if (-not $ClonePath) { throw "-ClonePath required" }
    if (-not $Branch)    { throw "-Branch required" }

    Push-Location $ClonePath
    try {
        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try { & git fetch -q origin $Branch 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }

        $preMergeHead = (& git rev-parse HEAD | Select-Object -Last 1)

        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try { & git merge --no-commit --no-ff FETCH_HEAD 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }

        $conflicted = @(& git diff --name-only --diff-filter=U | Where-Object { $_ -ne '' })

        if ($conflicted.Count -gt 0) {
            $localOnly = @(& git log --oneline 'FETCH_HEAD..HEAD')
            $nasOnly   = @(& git log --oneline 'HEAD..FETCH_HEAD')

            $prevEAP = $ErrorActionPreference
            $ErrorActionPreference = 'Continue'
            try { & git merge --abort 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }

            $result = [ordered]@{
                ok                 = $false
                repo_name          = $RepoName
                branch             = $Branch
                reason             = 'conflict'
                conflicted_files   = $conflicted
                local_only_commits = $localOnly
                nas_only_commits   = $nasOnly
                message            = "merge conflict for $RepoName ($Branch) -- $($conflicted.Count) file(s) conflicted, trial merge aborted"
            }
            Write-Output ($result | ConvertTo-Json -Compress -Depth 5)
            return
        }

        # No conflict. item-004/005 decide what happens next by comparing the
        # (still-staged, uncommitted) merged tree against FETCH_HEAD's tree.
        $nasSha = (& git rev-parse FETCH_HEAD | Select-Object -Last 1)
        $diffFromNas = @(& git diff --name-status FETCH_HEAD | Where-Object { $_ -ne '' })

        if ($diffFromNas.Count -gt 0) {
            # Merged tree still differs from NAS's tree (e.g. local carries its own
            # file alongside NAS's changes) -- same stop-and-report treatment as a
            # real conflict: abort, no auto-alignment, human judgment required.
            $localOnly = @(& git log --oneline 'FETCH_HEAD..HEAD')
            $nasOnly   = @(& git log --oneline 'HEAD..FETCH_HEAD')

            $prevEAP = $ErrorActionPreference
            $ErrorActionPreference = 'Continue'
            try { & git merge --abort 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }

            $result = [ordered]@{
                ok                 = $false
                repo_name          = $RepoName
                branch             = $Branch
                reason             = 'clean-but-differs'
                diff_from_nas      = $diffFromNas
                local_only_commits = $localOnly
                nas_only_commits   = $nasOnly
                message            = "merge for $RepoName ($Branch) has no conflicts but the merged tree would still differ from NAS's tree -- stopping for human judgment, no auto-alignment"
            }
            Write-Output ($result | ConvertTo-Json -Compress -Depth 5)
            return
        }

        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try { & git merge --abort 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }

        $backup = New-SyncBackupBranch -ClonePath $ClonePath -AtCommit $preMergeHead -TargetRef $nasSha -Branch $Branch

        $result = [ordered]@{
            ok            = $true
            repo_name     = $RepoName
            branch        = $Branch
            reason        = 'aligned'
            backup_branch = $backup.backup_branch
            head_sha      = $nasSha
            message       = "no conflict for $RepoName ($Branch) -- backed up pre-merge HEAD to $($backup.backup_branch) and aligned onto NAS ref $nasSha"
        }
        Write-Output ($result | ConvertTo-Json -Compress)
    } finally { Pop-Location }
}

# -- git-sync-upload-ahead action -----------------------------------------------------

function Get-AheadFileClassification {
    # Classifies the locally-ahead range (origin/$Branch..HEAD) into upload
    # paths (added/modified) vs delete paths (deleted), via a single
    # name-status diff against the fetched origin ref. Pure read, no I/O
    # mutation beyond the fetch itself.
    param([string]$ClonePath, [string]$Branch)

    Push-Location $ClonePath
    try {
        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try { & git fetch -q origin $Branch 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
        # Fail closed: a stale origin/<branch> would make the ancestor check in
        # Do-GitSyncUploadAhead (which guards the always-forced upload) unreliable.
        if ($LASTEXITCODE -ne 0) {
            throw "git-sync-upload-ahead: git fetch origin $Branch failed (exit $LASTEXITCODE) -- cannot trust the local origin/$Branch ref, so nothing was uploaded. Fix connectivity and retry."
        }

        $aheadCommits = @(& git rev-list "origin/$Branch..HEAD" | Where-Object { $_ -ne '' })
        if ($aheadCommits.Count -eq 0) {
            return [ordered]@{ has_ahead = $false; uploads = @(); deletes = @(); commits = @() }
        }

        $nameStatus = @(& git diff --no-renames --name-status "origin/$Branch..HEAD" | Where-Object { $_ -ne '' })
        $uploads = @()
        $deletes = @()
        foreach ($line in $nameStatus) {
            if ($line -match '^([AMD])\s+(.+)$') {
                if ($Matches[1] -eq 'D') { $deletes += $Matches[2] } else { $uploads += $Matches[2] }
            }
        }
        return [ordered]@{ has_ahead = $true; uploads = $uploads; deletes = $deletes; commits = @($aheadCommits) }
    } finally { Pop-Location }
}

function Invoke-GitIn {
    # Runs git in $Repo, never throws; returns Out (string lines, stderr included) and Code.
    param([string]$Repo, [string[]]$GitArgs)
    $prevEAP = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { $out = @(& git -C $Repo @GitArgs 2>&1); $code = $LASTEXITCODE } finally { $ErrorActionPreference = $prevEAP }
    return [pscustomobject]@{ Out = @($out | ForEach-Object { "$_" }); Code = $code }
}

function Resolve-LaggingMainTree {
    # v1.4.0: the NAS main tree is the clone's origin. After a -TempWorktree publish (and after a peer's one) it lags the real upstream,
    # so origin/<branch> is not the real tip. When the NAS leg shows the main tree strictly behind upstream, catch it up with the
    # backend's merge-ff -BranchName origin/<branch> (fast-forward only, no push) and fetch it again. A main tree that cannot be
    # fast-forwarded (peer files uncommitted, refused by the backend) is reported, never reset, stashed or cleaned (SPEC 2.4).
    # Returns ok / changed / leg / message; never throws.
    param([string]$ClonePath, [string]$Branch, [string]$RemoteRoot, $NasLeg)

    $sha = '^[0-9a-f]{40}$'
    $tip = if ($NasLeg -and $NasLeg.reachable) { [string]$NasLeg.upstream_sha } else { '' }
    $mainHead = if ($NasLeg -and $NasLeg.reachable) { [string]$NasLeg.head_sha } else { '' }
    $ahead = 0
    if ($NasLeg -and $NasLeg.Contains('ahead')) { $ahead = [int]$NasLeg.ahead }
    if ($tip -notmatch $sha -or $mainHead -notmatch $sha -or $mainHead -eq $tip -or $ahead -gt 0) {
        return [ordered]@{ ok = $true; changed = $false; leg = $NasLeg; message = '' }
    }
    try {
        Invoke-Backend @{ Action = 'merge-ff'; BranchName = "origin/$Branch"; RemoteRoot = $RemoteRoot } | Out-Null
    } catch {
        return [ordered]@{ ok = $false; changed = $false; leg = $NasLeg; message = "main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM ($mainHead is behind the real upstream tip $tip) and the backend refused merge-ff -BranchName origin/$Branch, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another session's uncommitted tracked files on the NAS main tree), then retry. Refusal: $($_.Exception.Message)" }
    }
    $fetch = Invoke-GitIn -Repo $ClonePath -GitArgs @('fetch', '-q', 'origin', $Branch)
    if ($fetch.Code -ne 0) {
        return [ordered]@{ ok = $false; changed = $false; leg = $NasLeg; message = "main-tree-not-fast-forwarded -- git fetch origin $Branch failed (exit $($fetch.Code)) after the NAS main tree was fast-forwarded: $($fetch.Out -join ' ')" }
    }
    return [ordered]@{ ok = $true; changed = $true; leg = (Get-NasLeg -RemoteRoot $RemoteRoot -Branch $Branch); message = '' }
}

function Invoke-DivergedRebase {
    # v1.4.0: the clone has diverged from origin/<branch> (its own commits plus commits it lacks). With a clean working tree the
    # local commits are rebased onto origin/<branch> so they can be uploaded; no backup branch is opened (the rebased commits are the clone's own and are uploaded next). A dirty tree
    # or a conflicting rebase refuses (rebase aborted, the local branch is exactly as before) and nothing is uploaded.
    param([string]$ClonePath, [string]$Branch, [string]$RepoName)

    $null = Invoke-GitIn -Repo $ClonePath -GitArgs @('update-index', '-q', '--refresh')
    $dirty = @((Invoke-GitIn -Repo $ClonePath -GitArgs @('status', '--porcelain')).Out | Where-Object { $_ -ne '' })
    if ($dirty.Count -gt 0) {
        Stop-UploadPrecheck 'DIVERGED_DIRTY_WORKTREE' "git-sync-upload-ahead: $RepoName ($Branch) has diverged -- origin/$Branch is not an ancestor of HEAD, and the local working tree is dirty ($($dirty -join ', ')), so the local commits cannot be rebased onto origin/$Branch. Nothing was uploaded. Clean the working tree, or merge origin/$Branch into the local branch first (git merge), then retry." -Files $dirty
    }
    $rb = Invoke-GitIn -Repo $ClonePath -GitArgs @('rebase', "origin/$Branch")
    if ($rb.Code -ne 0) {
        $conflicts = @((Invoke-GitIn -Repo $ClonePath -GitArgs @('diff', '--name-only', '--diff-filter=U')).Out | Where-Object { $_ -ne '' })
        $null = Invoke-GitIn -Repo $ClonePath -GitArgs @('rebase', '--abort')
        Stop-UploadPrecheck 'DIVERGED_REBASE_CONFLICT' "git-sync-upload-ahead: $RepoName ($Branch) has diverged and rebasing the local commits onto origin/$Branch conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/$Branch into the local branch yourself (git merge origin/$Branch), resolve it, then retry." -Files $conflicts
    }
}

function Complete-UploadAlignment {
    # v1.4.0: after the backend upload, bring everything to the published state and only then align the local clone:
    #   1. NAS main tree caught up when it lags upstream (merge-ff), origin fetched again
    #   2. the published commit (the backend's PUBLISHED sha, else the origin tip) is on origin/<branch>
    #   3. backend verify-published confirms it on upstream
    #   4. a dirty working tree and local commits that were not part of this upload block the alignment (nothing is discarded)
    #   5. local branch aligned onto origin/<branch> (checkout -B, no backup branch); head_sha must equal that tip
    # Returns an ordered result with ok; a failure names reason and leaves the local clone untouched.
    param(
        [string]$ClonePath, [string]$Branch, [string]$RemoteRoot, [string]$RepoName,
        $Classification, [string]$BackendText, [string]$BaseCommit, [string]$HeadAtStart, [string[]]$UploadedShas
    )

    $pubSeen = ''
    function New-Fail([string]$reason, [string]$message, [hashtable]$extra) {
        $r = [ordered]@{ ok = $false; repo_name = $RepoName; branch = $Branch; reason = $reason; published_sha = $pubSeen; message = "git-sync-upload-ahead: upload to NAS succeeded, but $message -- local clone left untouched, no checkout -B performed." }
        if ($extra) { foreach ($k in $extra.Keys) { $r[$k] = $extra[$k] } }
        return $r
    }

    $pm = [regex]::Matches($BackendText, 'PUBLISHED sha:\s*([0-9a-f]{40})')
    $pubFromBackend = if ($pm.Count -gt 0) { $pm[$pm.Count - 1].Groups[1].Value } else { '' }
    $pubSeen = $pubFromBackend

    $leg = Get-NasLeg -RemoteRoot $RemoteRoot -Branch $Branch
    $lag = Resolve-LaggingMainTree -ClonePath $ClonePath -Branch $Branch -RemoteRoot $RemoteRoot -NasLeg $leg
    if (-not $lag.ok) { return (New-Fail 'main-tree-not-fast-forwarded' $lag.message $null) }
    $fetch = Invoke-GitIn -Repo $ClonePath -GitArgs @('fetch', '-q', 'origin', $Branch)
    if ($fetch.Code -ne 0) { return (New-Fail 'fetch-failed' "git fetch origin $Branch failed (exit $($fetch.Code)): $($fetch.Out -join ' ')" $null) }

    $tip = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', '--verify', "origin/$Branch^{commit}")).Out | Select-Object -Last 1).Trim()
    if ($tip -notmatch '^[0-9a-f]{40}$') { return (New-Fail 'published-not-on-origin' "origin/$Branch cannot be resolved to a commit" $null) }
    $published = if ($pubFromBackend) { $pubFromBackend } else { $tip }
    $pubSeen = $published

    # the uploaded content is on origin: the published commit is in origin/<branch>; without a PUBLISHED line the tip moved past the base;
    # or the upstream tree already is the uploaded tree
    $landed = $false
    if ($pubFromBackend) { $landed = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('merge-base', '--is-ancestor', $published, "origin/$Branch")).Code -eq 0) }
    else { $landed = ($tip -ne $BaseCommit) }
    if (-not $landed) {
        $tipTree = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', "origin/$Branch^{tree}")).Out | Select-Object -Last 1).Trim()
        $headTree = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', "$HeadAtStart^{tree}")).Out | Select-Object -Last 1).Trim()
        if ($tipTree -and $tipTree -eq $headTree) { $landed = $true }
    }
    if (-not $landed) { return (New-Fail 'published-not-on-origin' "origin/$Branch ($tip) does not contain the published commit $published even after the NAS main tree was caught up" @{ upstream_tip = $tip }) }

    try { Invoke-Backend @{ Action = 'verify-published'; Commit = $published; BranchName = $Branch; RemoteRoot = $RemoteRoot } | Out-Null }
    catch { return (New-Fail 'verify-published-failed' "verify-published did not confirm $published on upstream ($($_.Exception.Message))" @{ upstream_tip = $tip }) }

    # v1.11.0: refresh the index stat first, so a file whose mtime changed but whose content did not is not reported as dirty
    $null = Invoke-GitIn -Repo $ClonePath -GitArgs @('update-index', '-q', '--refresh')
    $dirtyFiles = @((Invoke-GitIn -Repo $ClonePath -GitArgs @('status', '--porcelain')).Out | Where-Object { $_ -ne '' })
    if ($dirtyFiles.Count -gt 0) {
        # v1.11.0: verify-published already confirmed the commit on upstream, so this result is verified; only the local alignment is not done
        $r = New-Fail 'dirty-worktree' 'local working tree is dirty' @{ verified = $true; local_aligned = $false; dirty_files = $dirtyFiles; upstream_tip = $tip }
        $r['message'] = "git-sync-upload-ahead: upload to NAS succeeded and is verified on upstream ($published); local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: $($dirtyFiles -join ', ')"
        return $r
    }

    $localOnly = @((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-list', "origin/$Branch..HEAD")).Out | Where-Object { $_ -match '^[0-9a-f]{40}$' })
    $extras = @($localOnly | Where-Object { $UploadedShas -notcontains $_ })
    if ($extras.Count -gt 0) {
        return (New-Fail 'unpublished-local-commits' "the local clone holds $($extras.Count) commit(s) that were not part of this upload and are not on origin/${Branch}: $($extras -join ', '). Aligning would drop them" @{ unpublished_commits = $extras; upstream_tip = $tip })
    }

    $co = Invoke-GitIn -Repo $ClonePath -GitArgs @('checkout', '-q', '-B', $Branch, "origin/$Branch")
    if ($co.Code -ne 0) { Write-FailRecord -Code 'CHECKOUT_B_FAILED' -Summary "git-sync-upload-ahead $RepoName ($Branch) local alignment failed" -Detail (Get-FailDetail -Message "failed to checkout -B $Branch origin/${Branch}: $($co.Out -join ' ')" -Files @() -Published $published); throw "git-sync-upload-ahead: failed to checkout -B $Branch origin/${Branch}: $($co.Out -join ' ')" }
    $headNow = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', 'HEAD')).Out | Select-Object -Last 1).Trim()
    if ($headNow -ne $tip) {
        return [ordered]@{ ok = $false; repo_name = $RepoName; branch = $Branch; reason = 'head-not-upstream-tip'; published_sha = $published; upstream_tip = $tip; head_sha = $headNow; message = "git-sync-upload-ahead: local HEAD $headNow is not the upstream tip $tip after alignment" }
    }
    return [ordered]@{
        ok            = $true
        repo_name     = $RepoName
        branch        = $Branch
        uploaded      = $Classification.uploads
        deleted       = $Classification.deletes
        head_sha      = $headNow
        published_sha = $published
        upstream_tip  = $tip
        verified      = $true
        message       = "git-sync-upload-ahead: uploaded $($Classification.uploads.Count) file(s), deleted $($Classification.deletes.Count) file(s) for $RepoName ($Branch); published $published verified on upstream; local aligned onto origin/$Branch ($tip)"
    }
}

function Get-UploadAheadCommitBody {
    # v1.12.0: the full message (%B: body and trailers) of every local commit in origin/<Branch>..<Head>, in git log order,
    # one blank line between commits. Runs in the current directory (the clone).
    param([string]$Branch, [string]$Head)
    $oldEnc = [Console]::OutputEncoding
    [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
    try {
        $raw = (@(& git -c i18n.logOutputEncoding=UTF-8 log '--format=%B%x1e' "origin/$Branch..$Head") -join "`n")
    } finally { [Console]::OutputEncoding = $oldEnc }
    $parts = @($raw -split [char]0x1e | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })
    return ($parts -join "`n`n")
}

function New-UploadAheadCommitMessage {
    param([int]$UploadCount, [int]$DeleteCount, [string]$RepoName, [string]$Branch, [string]$CommitBody)
    return "sync: upload $UploadCount file(s), delete $DeleteCount file(s) from $RepoName ($Branch)`n`n$CommitBody"
}

function Do-GitSyncUploadAhead {
    # LOCAL_AHEAD convergence: push the locally-ahead range to the NAS via
    # synology-git-backend.ps1's sync-upload-ahead action (single dispatch
    # covering both uploads and deletes), then align the local clone onto
    # the now-updated origin ref -- unless the working tree is dirty, in
    # which case we stop and report without touching anything.
    #
    # Upload content is always read via `git show <HEAD sha>:<path>` (the
    # committed blob, pinned to the HEAD sha taken before the upload), never the checked-out working-tree file --
    # core.autocrlf can silently convert the working-tree copy to CRLF on
    # checkout even when the blob itself is pure LF, and reading the
    # working tree here would re-introduce exactly that CRLF pollution into
    # the NAS-side file. Content is force-normalized to LF-only defensively
    # and always written UTF-8 no-BOM.
    if (-not $RepoName)   { throw "-RepoName required" }
    if (-not $ClonePath)  { throw "-ClonePath required" }
    if (-not $RemoteRoot) { throw "-RemoteRoot required" }
    if (-not $Branch)     { throw "-Branch required" }

    $classification = Get-AheadFileClassification -ClonePath $ClonePath -Branch $Branch
    if (-not $classification.has_ahead) {
        Write-Output "git-sync-upload-ahead: $RepoName ($Branch) has no locally-ahead commits -- nothing to upload"
        return
    }

    # v1.4.0: the NAS main tree (this clone's origin) can lag the real upstream (after a -TempWorktree publish, or a peer's). Catch it up
    # with the backend's merge-ff first, so origin/<branch> is the real tip and the upload base below is right; a refusal stops here.
    $nasLeg = Get-NasLeg -RemoteRoot $RemoteRoot -Branch $Branch
    $lag = Resolve-LaggingMainTree -ClonePath $ClonePath -Branch $Branch -RemoteRoot $RemoteRoot -NasLeg $nasLeg
    if (-not $lag.ok) { Stop-UploadPrecheck 'MAIN_TREE_NOT_FAST_FORWARDED' "git-sync-upload-ahead: $($lag.message) Nothing was uploaded; the local clone is unchanged." }
    if ($lag.changed) {
        $nasLeg = $lag.leg
        $classification = Get-AheadFileClassification -ClonePath $ClonePath -Branch $Branch
        if (-not $classification.has_ahead) {
            Write-Output "git-sync-upload-ahead: $RepoName ($Branch) has no locally-ahead commits after the NAS main tree was caught up to upstream -- nothing to upload"
            return
        }
    }

    # The backend is always called with -Force (see below), so its baseline
    # guard no longer stops an upload that would overwrite NAS-only changes.
    # Refuse unless origin/<branch> is an ancestor of HEAD (pure fast-forward
    # range); Get-AheadFileClassification only counts commits and diffs the two
    # tips, which is wrong when the branches have diverged. v1.4.0: a diverged
    # clone with a clean working tree is rebased onto origin/<branch> first
    # (no backup branch, aborted on conflict) instead of being refused outright.
    $isAncestor = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('merge-base', '--is-ancestor', "origin/$Branch", 'HEAD')).Code -eq 0)
    if (-not $isAncestor) {
        $null = Invoke-DivergedRebase -ClonePath $ClonePath -Branch $Branch -RepoName $RepoName
        $classification = Get-AheadFileClassification -ClonePath $ClonePath -Branch $Branch
        if (-not $classification.has_ahead) {
            Write-Output "git-sync-upload-ahead: $RepoName ($Branch) has no locally-ahead commits after rebasing onto origin/$Branch -- nothing to upload"
            return
        }
        $isAncestor = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('merge-base', '--is-ancestor', "origin/$Branch", 'HEAD')).Code -eq 0)
    }
    # v1.3.8: the commit the uploaded files were edited from. origin/<branch> was just fetched and is an ancestor of
    # HEAD, so it is the merge-base; the backend refuses any file upstream changed after this commit.
    Push-Location $ClonePath
    try { $baseCommit = ("$(& git rev-parse --verify "origin/$Branch^{commit}")").Trim() } finally { Pop-Location }
    if ($baseCommit -notmatch '^[0-9a-f]{40}$') { Stop-UploadPrecheck 'BASE_COMMIT_UNRESOLVED' "git-sync-upload-ahead: cannot resolve origin/$Branch to a commit; nothing was uploaded." }
    Assert-UploadBaseIsRealTip -BaseCommit $baseCommit -Branch $Branch -NasLeg $nasLeg
    if (-not $isAncestor) {
        Stop-UploadPrecheck 'NOT_ANCESTOR_AFTER_REBASE' "git-sync-upload-ahead: $RepoName ($Branch) has diverged -- origin/$Branch is not an ancestor of HEAD, so uploading would overwrite NAS-side changes. Merge origin/$Branch into the local branch first (git-sync-test-merge / git merge), then retry."
    }
    # v1.4.0: what this upload covers; the alignment after the upload refuses to drop any other local commit.
    $headAtStart = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', 'HEAD')).Out | Select-Object -Last 1).Trim()
    $uploadedShas = @($classification.commits)
    $backendText = ''

    $tempDir = Join-Path ([IO.Path]::GetTempPath()) ("gsua-upload-" + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tempDir | Out-Null

    try {
        $fileMap = @()
        Push-Location $ClonePath
        try {
            foreach ($path in $classification.uploads) {
                # Read the blob as raw bytes (cmd.exe redirection), NOT through PowerShell's
                # line-splitting pipeline: `$raw -join "`n"` used to drop trailing blank lines.
                $blobTmp = Join-Path $tempDir ([Guid]::NewGuid().ToString('N') + '.blob')
                $prevEAP = $ErrorActionPreference
                $ErrorActionPreference = 'Continue'
                try { & cmd.exe /c "git show `"${headAtStart}:$path`" > `"$blobTmp`" 2>NUL" } finally { $ErrorActionPreference = $prevEAP }
                if ($LASTEXITCODE -ne 0) { throw "git-sync-upload-ahead: git show ${headAtStart}:$path failed" }

                $blobBytes = [IO.File]::ReadAllBytes($blobTmp)
                Remove-Item -LiteralPath $blobTmp -Force -ErrorAction SilentlyContinue
                $leafName = [IO.Path]::GetFileName($path)
                $localTempPath = Join-Path $tempDir ([Guid]::NewGuid().ToString('N') + '-' + $leafName)
                # v1.7.1: a blob that is not valid UTF-8, or holds a NUL byte, is binary (PNG, exe, ...): upload its bytes unchanged.
                # Decoding it as text replaced 0x89 with EF BF BD and dropped 0x0D bytes, corrupting images and executables.
                $content = $null
                if ([Array]::IndexOf($blobBytes, [byte]0) -lt 0) {
                    try { $content = [Text.UTF8Encoding]::new($false, $true).GetString($blobBytes) } catch { $content = $null }
                }
                if ($null -eq $content) {
                    [IO.File]::WriteAllBytes($localTempPath, $blobBytes)
                } else {
                    $content = ($content -replace "`r`n", "`n") -replace "`r", "`n"
                    if ($content.Length -gt 0 -and -not $content.EndsWith("`n")) { $content += "`n" }
                    [IO.File]::WriteAllText($localTempPath, $content, [Text.UTF8Encoding]::new($false))
                }
                $fileMap += [ordered]@{ local = $localTempPath.Replace('\', '/'); remote = $path }
            }

            $commitBody = Get-UploadAheadCommitBody -Branch $Branch -Head $headAtStart
        } finally { Pop-Location }

        $fileMapFile = Join-Path $tempDir 'filemap.json'
        [IO.File]::WriteAllText($fileMapFile, (@($fileMap) | ConvertTo-Json -Depth 6), [Text.UTF8Encoding]::new($false))

        $commitMessage = New-UploadAheadCommitMessage -UploadCount $classification.uploads.Count -DeleteCount $classification.deletes.Count -RepoName $RepoName -Branch $Branch -CommitBody $commitBody
        $msgFile = Join-Path $tempDir 'message.txt'
        [IO.File]::WriteAllText($msgFile, $commitMessage, [Text.UTF8Encoding]::new($false))

        # Always -Force: the staged content comes from the committed git blob
        # and the staging path is a fresh GUID per call, so the backend
        # baseline guard can never find a baseline for an already-tracked
        # file. Divergence is guarded by the ancestor check above instead.
        $backendArgs = @{
            Action      = 'sync-upload-ahead'
            RemoteRoot  = $RemoteRoot
            FileMapFile = $fileMapFile
            MessageFile = $msgFile
            Force       = $true
            BaseCommit  = $baseCommit
        }
        if ($TempWorktree) { $backendArgs['TempWorktree'] = $true }
        if ($classification.deletes.Count -gt 0) { $backendArgs['DeletePaths'] = ($classification.deletes -join ',') }

        $backendText = (@(Invoke-Backend $backendArgs) | ForEach-Object { "$_" }) -join "`n"
    } finally {
        if ($env:GSUA_KEEP_UPLOAD_TMP) { Write-Host "DEBUG tempDir kept: $tempDir" } else { Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue }
    }

    # Upload succeeded on the NAS side. v1.4.0: catch the NAS main tree up if it lags, verify the published commit on upstream, and only
    # then (clean working tree, no other local commits) back up and align the local clone onto origin/<branch>, the published tip.
    $result = Complete-UploadAlignment -ClonePath $ClonePath -Branch $Branch -RemoteRoot $RemoteRoot -RepoName $RepoName `
        -Classification $classification -BackendText $backendText -BaseCommit $baseCommit -HeadAtStart $headAtStart -UploadedShas $uploadedShas
    if (-not $result.ok) {
        Write-FailRecord -Code ((([string]$result.reason).ToUpper()) -replace '[^A-Z0-9]', '_') -Summary "git-sync-upload-ahead $RepoName ($Branch) local alignment failed" -Detail (Get-FailDetail -Message ([string]$result.message) -Files @(@($result.dirty_files) + @($result.unpublished_commits) | Where-Object { $_ }) -Published ([string]$result.published_sha))
    }
    Write-Output ($result | ConvertTo-Json -Compress -Depth 5)
    # a dirty working tree keeps its long-standing exit 0; every other failed alignment is a failed publish for the caller's exit code
    if (-not $result.ok -and $result.reason -ne 'dirty-worktree') { exit 1 }
}

# -- git-sync-branches (v1.5.0) ------------------------------------------------------

function Get-CloneHeads {
    param([string]$Repo)
    $h = [ordered]@{}
    $r = Invoke-GitIn -Repo $Repo -GitArgs @('for-each-ref', '--format=%(objectname) %(refname)', 'refs/heads')
    foreach ($l in $r.Out) {
        if ($l -match '^([0-9a-f]{40}) refs/heads/(.+)$') { $h[$Matches[2]] = $Matches[1] }
    }
    return $h
}

function Get-RemoteHeads {
    # backend branch-heads: one JSON line {nas_current, upstream_remote, nas:{b:sha}, upstream:{b:sha}}
    param([string]$RemoteRoot)
    $raw = @(Invoke-Backend @{ Action = 'branch-heads'; RemoteRoot = $RemoteRoot }) | ForEach-Object { "$_" }
    $line = @($raw | Where-Object { $_ -like '{*' }) | Select-Object -Last 1
    if (-not $line) { throw "branch-heads returned no JSON: $($raw -join ' | ')" }
    $j = $line | ConvertFrom-Json
    $nas = [ordered]@{}; $up = [ordered]@{}
    if ($j.nas) { foreach ($pr in $j.nas.PSObject.Properties) { $nas[$pr.Name] = [string]$pr.Value } }
    if ($j.upstream) { foreach ($pr in $j.upstream.PSObject.Properties) { $up[$pr.Name] = [string]$pr.Value } }
    return [pscustomobject]@{ Current = [string]$j.nas_current; Nas = $nas; Up = $up }
}

function Test-IsAncestor {
    param([string]$Repo, [string]$A, [string]$B)
    return ((Invoke-GitIn -Repo $Repo -GitArgs @('merge-base', '--is-ancestor', $A, $B)).Code -eq 0)
}

function Sync-CloneNasBranches {
    # clone <-> NAS for every branch in $Names, never forced. Returns notes keyed by branch for the ones that could not be synced.
    param([string]$Clone, [string[]]$Names, $CloneHeads, $Remote, [string]$CloneCurrent, [hashtable]$Notes)
    foreach ($n in $Names) {
        $c = $CloneHeads[$n]; $s = $Remote.Nas[$n]
        if (-not $c -and -not $s) { continue }
        if ($c -and $s -and $c -eq $s) { continue }
        if ($c -and (-not $s -or (Test-IsAncestor $Clone $s $c))) {
            if ($n -eq $Remote.Current) { $Notes[$n] = 'nas-checked-out-behind-clone (use git-sync-upload-ahead)'; continue }
            $r = Invoke-GitIn -Repo $Clone -GitArgs @('push', '-q', 'origin', "refs/heads/${n}:refs/heads/$n")
            if ($r.Code -ne 0) { $Notes[$n] = "push-to-nas-failed: $(($r.Out | Select-Object -Last 2) -join ' | ')" }
        } elseif ($s -and (-not $c -or (Test-IsAncestor $Clone $c $s))) {
            if ($n -eq $CloneCurrent) { $Notes[$n] = 'clone-checked-out-behind-nas (use git-sync-ff)'; continue }
            $r = Invoke-GitIn -Repo $Clone -GitArgs @('fetch', '-q', 'origin', "refs/heads/${n}:refs/heads/$n")
            if ($r.Code -ne 0) { $Notes[$n] = "fetch-from-nas-failed: $(($r.Out | Select-Object -Last 2) -join ' | ')" }
        } else {
            $Notes[$n] = 'diverged-clone-nas'
        }
    }
}

function Invoke-PruneStaleTracking {
    # v1.6.0 -PruneStale: a stale origin/X (the NAS no longer has X) is deleted only when nothing is lost -- a local branch contains
    # its tip, or git cherry <Base> shows no commit of it missing from <Base>; otherwise local branch X is created at that tip
    # (restored) so this run syncs it to the NAS and upstream. A local X that exists but does not contain the tip is left (kept).
    param([string]$Clone, [string]$Base)
    $pruned = @(); $restored = @(); $kept = @()
    $dry = Invoke-GitIn -Repo $Clone -GitArgs @('remote', 'prune', '--dry-run', 'origin')
    foreach ($t in @($dry.Out | ForEach-Object { if ($_ -match '\[would prune\]\s+origin/(\S+)') { $Matches[1] } })) {
        $sha = ((Invoke-GitIn -Repo $Clone -GitArgs @('rev-parse', '-q', '--verify', "refs/remotes/origin/$t")).Out -join '').Trim()
        if ($sha -notmatch '^[0-9a-f]{40}$') { continue }
        $holders = @((Invoke-GitIn -Repo $Clone -GitArgs @('for-each-ref', '--contains', $sha, '--format=%(refname)', 'refs/heads')).Out | Where-Object { $_ })
        $unmerged = $true
        if (-not $holders -and $Base) {
            $ch = Invoke-GitIn -Repo $Clone -GitArgs @('cherry', $Base, $sha)
            $unmerged = ($ch.Code -ne 0) -or (@($ch.Out | Where-Object { $_ -like '+*' }).Count -gt 0)
        }
        if ($holders -or -not $unmerged) {
            $r = Invoke-GitIn -Repo $Clone -GitArgs @('update-ref', '-d', "refs/remotes/origin/$t", $sha)
            if ($r.Code -eq 0) { $pruned += $t }
        } elseif (((Invoke-GitIn -Repo $Clone -GitArgs @('rev-parse', '-q', '--verify', "refs/heads/$t")).Code) -ne 0) {
            $r = Invoke-GitIn -Repo $Clone -GitArgs @('branch', '-q', $t, $sha)
            if ($r.Code -eq 0) { $restored += $t } else { $kept += $t }
        } else { $kept += $t }
    }
    return [pscustomobject]@{ Pruned = $pruned; Restored = $restored; Kept = $kept }
}

function Do-GitSyncBranches {
    # Every branch made equal (same SHA) on local clone, NAS tree and upstream, never forced:
    # clone <-> NAS through the clone's origin, NAS <-> upstream through backend push-branch, then clone <-> NAS again.
    if (-not $RepoName -or -not $ClonePath -or -not $RemoteRoot) { throw 'git-sync-branches requires -RepoName -ClonePath -RemoteRoot' }
    if (-not (Test-Path (Join-Path $ClonePath '.git'))) { throw "git-sync-branches: not a git clone: $ClonePath" }
    if ($RemoteRoot -notmatch '^/') { throw "git-sync-branches: RemoteRoot '$RemoteRoot' is not a POSIX path (set MSYS_NO_PATHCONV=1 under Git Bash)" }

    Invoke-GitIn -Repo $ClonePath -GitArgs @('fetch', '-q', 'origin') | Out-Null
    $cloneCurrent = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('symbolic-ref', '-q', '--short', 'HEAD')).Out -join '').Trim()
    $notes = @{}
    $pr = $null
    if ($PruneStale) { $pr = Invoke-PruneStaleTracking -Clone $ClonePath -Base $(if ($Branch) { $Branch } else { 'master' }) }

    $cloneHeads = Get-CloneHeads $ClonePath
    $remote = Get-RemoteHeads $RemoteRoot
    $all = @(@($cloneHeads.Keys) + @($remote.Nas.Keys) + @($remote.Up.Keys) | Sort-Object -Unique)
    if ($Branches) { $all = @($Branches -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }

    Sync-CloneNasBranches -Clone $ClonePath -Names $all -CloneHeads $cloneHeads -Remote $remote -CloneCurrent $cloneCurrent -Notes $notes

    $remote = Get-RemoteHeads $RemoteRoot
    $toPush = @($all | Where-Object { $_ -ne $remote.Current -and ($remote.Nas[$_] -or $remote.Up[$_]) -and $remote.Nas[$_] -ne $remote.Up[$_] })
    if ($toPush.Count -gt 0) {
        try {
            $pbOut = @(Invoke-Backend @{ Action = 'push-branch'; BranchName = ($toPush -join ','); RemoteRoot = $RemoteRoot }) | ForEach-Object { "$_" }
        } catch { $pbOut = @("$($_.Exception.Message)") }
        foreach ($l in ($pbOut -join ' | ') -split ' \| ') {
            if ($l -match '^BRANCH (\S+) (DIVERGED|MISSING|PUSH_REJECTED|SECRET_SCANNER_REJECTED|VERIFY_MISMATCH)') { $notes[$Matches[1]] = "nas-upstream-$($Matches[2])" }
        }
    }

    $cloneHeads = Get-CloneHeads $ClonePath
    $remote = Get-RemoteHeads $RemoteRoot
    Sync-CloneNasBranches -Clone $ClonePath -Names $all -CloneHeads $cloneHeads -Remote $remote -CloneCurrent $cloneCurrent -Notes $notes

    $cloneHeads = Get-CloneHeads $ClonePath
    $remote = Get-RemoteHeads $RemoteRoot
    $rows = @(); $missing = 0; $mismatch = 0
    foreach ($n in $all) {
        $c = [string]$cloneHeads[$n]; $s = [string]$remote.Nas[$n]; $u = [string]$remote.Up[$n]
        $present = @(@($c, $s, $u) | Where-Object { $_ })
        $missing += (3 - $present.Count)
        if ((@($present | Sort-Object -Unique)).Count -gt 1) { $mismatch++ }
        $state = if ($present.Count -eq 3 -and $c -eq $s -and $s -eq $u) { 'SYNCED' } elseif ($notes[$n]) { $notes[$n] } else { 'NOT_SYNCED' }
        $rows += [ordered]@{ name = $n; clone = $c; nas = $s; upstream = $u; state = $state }
    }
    $prune = Invoke-GitIn -Repo $ClonePath -GitArgs @('remote', 'prune', '--dry-run', 'origin')
    $stale = @($prune.Out | ForEach-Object { if ($_ -match '\[would prune\]\s+(\S+)') { $Matches[1] } })
    $result = [ordered]@{
        ok = ($missing -eq 0 -and $mismatch -eq 0); repo_name = $RepoName; branch_count = $all.Count
        missing_count = $missing; mismatch_count = $mismatch; stale_tracking = $stale; branches = $rows
    }
    if ($pr) { $result['pruned'] = @($pr.Pruned); $result['restored'] = @($pr.Restored); $result['kept'] = @($pr.Kept) }
    Write-Output ($result | ConvertTo-Json -Compress -Depth 5)
    if (-not $result.ok) { exit 1 }
}

# -- git-archive-branches / git-snapshot-backup (v1.6.0) -------------------------------

function Do-GitArchiveBranches {
    # Closing route for branches that will not be merged: the backend's archive-branch (v2.30.0) moves each NAS+upstream-equal
    # branch to archive/<b> on both hops; the clone then fetches archive/<b> and drops its own <b> (sha-guarded) and origin/<b>.
    # A clone copy of <b> that differs from the NAS is refused before anything moves, so no clone-only commit is lost.
    if (-not $RepoName -or -not $ClonePath -or -not $RemoteRoot -or -not $Branches) { throw 'git-archive-branches requires -RepoName -ClonePath -RemoteRoot -Branches a,b' }
    if (-not (Test-Path (Join-Path $ClonePath '.git'))) { throw "git-archive-branches: not a git clone: $ClonePath" }
    if ($RemoteRoot -notmatch '^/') { throw "git-archive-branches: RemoteRoot '$RemoteRoot' is not a POSIX path (set MSYS_NO_PATHCONV=1 under Git Bash)" }
    $list = @($Branches -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    Invoke-GitIn -Repo $ClonePath -GitArgs @('fetch', '-q', 'origin') | Out-Null
    $cloneCurrent = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('symbolic-ref', '-q', '--short', 'HEAD')).Out -join '').Trim()
    $cloneHeads = Get-CloneHeads $ClonePath
    $remote = Get-RemoteHeads $RemoteRoot
    $states = [ordered]@{}; $send = @()
    foreach ($b in $list) {
        $c = [string]$cloneHeads[$b]; $s = [string]$remote.Nas[$b]
        if ($b -eq $cloneCurrent) { $states[$b] = 'clone-checked-out'; continue }
        if ($c -and $s -and $c -ne $s) { $states[$b] = 'clone-differs-from-nas'; continue }
        if ($c -and -not $s -and $c -ne [string]$remote.Nas["archive/$b"]) { $states[$b] = 'clone-only'; continue }
        $send += $b
    }
    if ($send.Count -gt 0) {
        try { $abOut = @(Invoke-Backend @{ Action = 'archive-branch'; BranchName = ($send -join ','); RemoteRoot = $RemoteRoot }) | ForEach-Object { "$_" } }
        catch { $abOut = @("$($_.Exception.Message)") }
        foreach ($l in ($abOut -join ' | ') -split ' \| ') {
            if ($l -match '^BRANCH (\S+) ([A-Z_]+)') { $states[$Matches[1]] = $Matches[2] }
        }
    }
    $rows = @()
    foreach ($b in $list) {
        $st = if ($states.Contains($b)) { $states[$b] } else { 'NO_RESULT' }
        if ($st -in 'ARCHIVED', 'ALREADY') {
            $f = Invoke-GitIn -Repo $ClonePath -GitArgs @('fetch', '-q', 'origin', "refs/heads/archive/${b}:refs/heads/archive/$b")
            $c = [string]$cloneHeads[$b]
            if ($c) { Invoke-GitIn -Repo $ClonePath -GitArgs @('update-ref', '-d', "refs/heads/$b", $c) | Out-Null }
            Invoke-GitIn -Repo $ClonePath -GitArgs @('update-ref', '-d', "refs/remotes/origin/$b") | Out-Null
            if ($f.Code -ne 0) { $st = 'clone-fetch-archive-failed' }
        }
        $a = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', '-q', '--verify', "refs/heads/archive/$b")).Out -join '').Trim()
        $rows += [ordered]@{ name = $b; state = $st; archive = "archive/$b"; sha = $a }
    }
    $bad = @($rows | Where-Object { $_.state -notin 'ARCHIVED', 'ALREADY' })
    $result = [ordered]@{ ok = ($bad.Count -eq 0); repo_name = $RepoName; archived_count = ($rows.Count - $bad.Count); failed_count = $bad.Count; branches = $rows }
    Write-Output ($result | ConvertTo-Json -Compress -Depth 5)
    if (-not $result.ok) { exit 1 }
}

function Do-GitDeleteBranches {
    # Closing route for a branch that has ended (v1.7.0): deletes <b> on all three layers, never forced. The branch must have the
    # same tip on every layer that holds it (a clone copy that differs from the NAS is refused before anything moves), must not be
    # checked out, and master/main are refused. With -Bundle the NAS tip is first saved by the backend's bundle-branch (a restore-
    # verified git bundle under /home/jenkins/git-bundles/<repo>/); a branch that was not BUNDLED is never deleted. The delete itself
    # is the backend's retire-branch (NAS + upstream, sha-guarded), then the clone drops its own <b> (sha-guarded) and origin/<b>.
    if (-not $RepoName -or -not $ClonePath -or -not $RemoteRoot -or -not $Branches) { throw 'git-delete-branches requires -RepoName -ClonePath -RemoteRoot -Branches a,b' }
    if (-not (Test-Path (Join-Path $ClonePath '.git'))) { throw "git-delete-branches: not a git clone: $ClonePath" }
    if ($RemoteRoot -notmatch '^/') { throw "git-delete-branches: RemoteRoot '$RemoteRoot' is not a POSIX path (set MSYS_NO_PATHCONV=1 under Git Bash)" }
    $list = @($Branches -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    Invoke-GitIn -Repo $ClonePath -GitArgs @('fetch', '-q', 'origin') | Out-Null
    $cloneCurrent = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('symbolic-ref', '-q', '--short', 'HEAD')).Out -join '').Trim()
    $cloneHeads = Get-CloneHeads $ClonePath
    $remote = Get-RemoteHeads $RemoteRoot
    $states = [ordered]@{}; $shas = [ordered]@{}; $bundles = [ordered]@{}; $send = @()
    foreach ($b in $list) {
        $c = [string]$cloneHeads[$b]; $s = [string]$remote.Nas[$b]; $u = [string]$remote.Up[$b]
        $held = @($c, $s, $u | Where-Object { $_ } | Select-Object -Unique)
        if ($b -in 'master', 'main') { $states[$b] = 'refused-main'; continue }
        if ($b -eq $cloneCurrent -or $b -eq $remote.Current) { $states[$b] = 'checked-out'; continue }
        if ($held.Count -eq 0) { $states[$b] = 'ALREADY'; continue }
        if ($held.Count -gt 1) { $states[$b] = 'tips-differ'; continue }
        if ($Bundle -and -not $s) { $states[$b] = 'not-on-nas'; continue }
        $shas[$b] = $held[0]; $send += $b
    }
    if ($Bundle -and $send.Count -gt 0) {
        $entries = ($send | ForEach-Object { "$_@$($shas[$_])" }) -join ','
        try { $bbOut = @(Invoke-Backend @{ Action = 'bundle-branch'; BranchName = $entries; RemoteRoot = $RemoteRoot }) | ForEach-Object { "$_" } }
        catch { $bbOut = @("$($_.Exception.Message)") }
        $bundled = @()
        foreach ($l in ($bbOut -join ' | ') -split ' \| ') {
            if ($l -match '^BRANCH (\S+) BUNDLED path=(\S+)') { $bundled += $Matches[1]; $bundles[$Matches[1]] = $Matches[2] }
            elseif ($l -match '^BRANCH (\S+) ([A-Z_]+)') { $states[$Matches[1]] = "bundle-$($Matches[2])" }
        }
        $send = @($send | Where-Object { $bundled -contains $_ })
    }
    if ($send.Count -gt 0) {
        $entries = ($send | ForEach-Object { "$_@$($shas[$_])" }) -join ','
        try { $rbOut = @(Invoke-Backend @{ Action = 'retire-branch'; BranchName = $entries; RemoteRoot = $RemoteRoot }) | ForEach-Object { "$_" } }
        catch { $rbOut = @("$($_.Exception.Message)") }
        foreach ($l in ($rbOut -join ' | ') -split ' \| ') {
            if ($l -match '^BRANCH (\S+) ([A-Z_]+)') { $states[$Matches[1]] = $Matches[2] }
        }
    }
    $rows = @()
    foreach ($b in $list) {
        $st = if ($states.Contains($b)) { $states[$b] } else { 'NO_RESULT' }
        if ($st -in 'RETIRED', 'ALREADY') {
            $c = [string]$cloneHeads[$b]
            if ($c) { Invoke-GitIn -Repo $ClonePath -GitArgs @('update-ref', '-d', "refs/heads/$b", $c) | Out-Null }
            Invoke-GitIn -Repo $ClonePath -GitArgs @('update-ref', '-d', "refs/remotes/origin/$b") | Out-Null
        }
        $row = [ordered]@{ name = $b; state = $st; sha = [string]$shas[$b] }
        if ($bundles.Contains($b)) { $row['bundle'] = $bundles[$b] }
        $rows += $row
    }
    $bad = @($rows | Where-Object { $_.state -notin 'RETIRED', 'ALREADY' })
    $result = [ordered]@{ ok = ($bad.Count -eq 0); repo_name = $RepoName; deleted_count = ($rows.Count - $bad.Count); failed_count = $bad.Count; branches = $rows }
    Write-Output ($result | ConvertTo-Json -Compress -Depth 5)
    if (-not $result.ok) { exit 1 }
}

function Do-GitSnapshotBackup {
    # Backs up the local clone's uncommitted state (tracked changes and untracked, non-ignored files) as a commit on
    # backup/pre-sync-<UTC ts>-clone (temporary index, parent HEAD; the real index and tree are untouched), pushes it to the NAS
    # (origin) and upstream (backend push-branch) and verifies it on both. -Align then copies the changed files to
    # C:\ClaudeCode\tmp\.trash\<date>\<repo>-<ts>\ and resets/cleans the tree (ignored files kept). A clean tree is a no-op.
    if (-not $RepoName -or -not $ClonePath -or -not $RemoteRoot) { throw 'git-snapshot-backup requires -RepoName -ClonePath -RemoteRoot' }
    if (-not (Test-Path (Join-Path $ClonePath '.git'))) { throw "git-snapshot-backup: not a git clone: $ClonePath" }
    if ($RemoteRoot -notmatch '^/') { throw "git-snapshot-backup: RemoteRoot '$RemoteRoot' is not a POSIX path (set MSYS_NO_PATHCONV=1 under Git Bash)" }
    $gd = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', '--absolute-git-dir')).Out -join '').Trim()
    foreach ($m in 'MERGE_HEAD', 'rebase-merge', 'rebase-apply') { if (Test-Path (Join-Path $gd $m)) { throw "git-snapshot-backup: a merge or rebase is in progress in $ClonePath; finish or abort it first." } }
    $head = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', 'HEAD')).Out -join '').Trim()
    $dirty = @((Invoke-GitIn -Repo $ClonePath -GitArgs @('status', '--porcelain', '--untracked-files=all')).Out | Where-Object { $_ })
    if ($dirty.Count -eq 0) {
        Write-Output (([ordered]@{ ok = $true; repo_name = $RepoName; snapshot = $null; head = $head; aligned = $false }) | ConvertTo-Json -Compress)
        return
    }
    $ts = (Get-Date).ToUniversalTime().ToString('yyyyMMdd-HHmmss')
    $b = "backup/pre-sync-$ts-clone"
    $idx = Join-Path ([IO.Path]::GetTempPath()) "sas-snap-$ts.idx"
    $prevIdx = $env:GIT_INDEX_FILE
    try {
        $env:GIT_INDEX_FILE = $idx
        $r1 = Invoke-GitIn -Repo $ClonePath -GitArgs @('read-tree', 'HEAD')
        $r2 = Invoke-GitIn -Repo $ClonePath -GitArgs @('add', '-A')
        $tree = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('write-tree')).Out -join '').Trim()
    } finally { $env:GIT_INDEX_FILE = $prevIdx; Remove-Item -LiteralPath $idx -Force -ErrorAction SilentlyContinue }
    if ($r1.Code -ne 0 -or $r2.Code -ne 0 -or $tree -notmatch '^[0-9a-f]{40}$') { throw "git-snapshot-backup: building the snapshot tree failed: $(($r1.Out + $r2.Out) -join ' | ')" }
    $sha = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('commit-tree', $tree, '-p', 'HEAD', '-m', 'backup: snapshot of uncommitted clone tree')).Out -join '').Trim()
    if ($sha -notmatch '^[0-9a-f]{40}$') { throw "git-snapshot-backup: commit-tree failed: $sha" }
    $u = Invoke-GitIn -Repo $ClonePath -GitArgs @('update-ref', "refs/heads/$b", $sha, '')
    if ($u.Code -ne 0) { throw "git-snapshot-backup: cannot create $b : $($u.Out -join ' | ')" }
    $files = @((Invoke-GitIn -Repo $ClonePath -GitArgs @('-c', 'core.quotepath=off', 'diff', '--no-renames', '--name-status', 'HEAD', $sha)).Out | Where-Object { $_ -match '^[A-Z]\t' })
    $p = Invoke-GitIn -Repo $ClonePath -GitArgs @('push', '-q', 'origin', "refs/heads/${b}:refs/heads/$b")
    $pbText = ''
    if ($p.Code -eq 0) {
        try { $pbText = (@(Invoke-Backend @{ Action = 'push-branch'; BranchName = $b; RemoteRoot = $RemoteRoot }) | ForEach-Object { "$_" }) -join ' | ' }
        catch { $pbText = "$($_.Exception.Message)" }
    }
    $remote = Get-RemoteHeads $RemoteRoot
    $verified = ($remote.Nas[$b] -eq $sha -and $remote.Up[$b] -eq $sha)
    $result = [ordered]@{
        ok = $verified; repo_name = $RepoName; snapshot = $b; sha = $sha; head = $head
        files = @($files | ForEach-Object { $_ -replace "`t", ' ' }); nas = [string]$remote.Nas[$b]; upstream = [string]$remote.Up[$b]; aligned = $false
    }
    if (-not $verified) {
        $result['reason'] = if ($p.Code -ne 0) { "push-to-nas-failed: $(($p.Out | Select-Object -Last 2) -join ' | ')" } elseif ($pbText -match 'GL-HOOK-ERR|SECRET_SCANNER') { 'SECRET_SCANNER_REJECTED' } else { "upstream-not-verified: $pbText" }
    } elseif ($Align) {
        $copyDir = Join-Path 'C:\ClaudeCode\tmp\.trash' (Join-Path $ts.Substring(0, 8) "$RepoName-$ts")
        $keep = @((Invoke-GitIn -Repo $ClonePath -GitArgs @('-c', 'core.quotepath=off', 'diff', '--no-renames', '--name-only', '--diff-filter=d', 'HEAD', $sha)).Out | Where-Object { $_ })
        foreach ($f in $keep) {
            $src = Join-Path $ClonePath $f
            if (Test-Path -LiteralPath $src -PathType Leaf) {
                $dst = Join-Path $copyDir $f
                New-Item -ItemType Directory -Force -Path (Split-Path $dst -Parent) | Out-Null
                Copy-Item -LiteralPath $src -Destination $dst -Force
            }
        }
        Invoke-GitIn -Repo $ClonePath -GitArgs @('reset', '-q', '--hard', 'HEAD') | Out-Null
        Invoke-GitIn -Repo $ClonePath -GitArgs @('clean', '-fdq') | Out-Null
        $left = @((Invoke-GitIn -Repo $ClonePath -GitArgs @('status', '--porcelain', '--untracked-files=all')).Out | Where-Object { $_ })
        $result['aligned'] = ($left.Count -eq 0); $result['copy'] = $copyDir
        if ($left.Count -ne 0) { $result['ok'] = $false; $result['reason'] = "align-not-clean: $($left -join ' | ')" }
    }
    Write-Output ($result | ConvertTo-Json -Compress -Depth 5)
    if (-not $result.ok) { exit 1 }
}

# -- py3-shim-install --------------------------------------------------------------------
# Installs bash shims `python3` and `python` into a shim directory so Git Bash has a working python3 without a manual
# PYTHONHOME or a rewritten script path. Each shim exports PYTHONHOME and PYTHONUTF8=1, converts an argument of the form
# /<drive>/... to <drive>:/... with cygpath, and runs <PythonHome>/python.exe. -AddToBashrc puts the shim directory first
# on PATH in ~/.bashrc inside a marker block (idempotent). Fails closed: python.exe not found -> ok:false, nothing written.

function ConvertTo-PosixDrivePath([string]$WinPath) {
    $p = $WinPath -replace '\\', '/'
    if ($p -match '^([A-Za-z]):(.*)$') { $p = '/' + $Matches[1].ToLower() + $Matches[2] }
    return $p
}

function Write-TextIfChanged([string]$Path, [string]$Text) {
    $enc = New-Object System.Text.UTF8Encoding($false)
    if (Test-Path -LiteralPath $Path -PathType Leaf) {
        if ([IO.File]::ReadAllText($Path, $enc) -ceq $Text) { return 'unchanged' }
    }
    [IO.File]::WriteAllText($Path, $Text, $enc)
    return 'written'
}

function Do-Py3ShimInstall {
    $result = [ordered]@{ ok = $false; shim_dir = $null; python_home = $null; files = @(); bashrc = 'skipped'; verified = $false }

    # 1. python home
    $home3 = $PythonHome
    if (-not $home3) {
        $root = Join-Path $env:LOCALAPPDATA 'Programs\Python'
        if (Test-Path -LiteralPath $root -PathType Container) {
            $cands = @(Get-ChildItem -LiteralPath $root -Directory -Filter 'Python3*' -ErrorAction SilentlyContinue |
                Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'python.exe') -PathType Leaf } |
                Sort-Object { $n = ($_.Name -replace '[^0-9]', ''); if ($n) { [int]$n } else { 0 } } -Descending)
            if ($cands.Count -gt 0) { $home3 = $cands[0].FullName }
        }
    }
    if (-not $home3 -or -not (Test-Path -LiteralPath (Join-Path $home3 'python.exe') -PathType Leaf)) {
        $result.reason = 'python-not-found'
        $result.detail = if ($home3) { "no python.exe under $home3" } else { 'no Python3* install under LOCALAPPDATA\Programs\Python; pass -PythonHome' }
        Write-Output ($result | ConvertTo-Json -Compress)
        exit 1
    }
    $home3 = (Resolve-Path -LiteralPath $home3).ProviderPath.TrimEnd('\', '/')
    $result.python_home = $home3

    # 2. shim directory
    $shim = if ($ShimDir) { $ShimDir } else { Join-Path $env:USERPROFILE '.claude\py3-shim' }
    if (-not (Test-Path -LiteralPath $shim -PathType Container)) { New-Item -ItemType Directory -Path $shim -Force | Out-Null }
    $shim = (Resolve-Path -LiteralPath $shim).ProviderPath.TrimEnd('\', '/')
    $result.shim_dir = $shim

    # 3. shim body (LF endings, no BOM)
    $homeFwd = ($home3 -replace '\\', '/') -replace "'", "'\''"
    $lines = @(
        '#!/usr/bin/env bash',
        '# generated by synology-agent-script py3-shim-install; do not edit',
        "export PYTHONHOME='$homeFwd'",
        'export PYTHONUTF8=1',
        'args=()',
        'for a in "$@"; do',
        '  case "$a" in',
        '    /[A-Za-z]/*) args+=("$(cygpath -m "$a")") ;;',
        '    *) args+=("$a") ;;',
        '  esac',
        'done',
        'exec "$PYTHONHOME/python.exe" "${args[@]}"'
    )
    $body = ($lines -join "`n") + "`n"
    $files = @()
    foreach ($n in @('python3', 'python')) {
        $f = Join-Path $shim $n
        $st = Write-TextIfChanged -Path $f -Text $body
        $files += $f
    }
    $result.files = $files

    # 4. bashrc
    if ($AddToBashrc) {
        $rc = if ($BashrcPath) { $BashrcPath } else { Join-Path $env:USERPROFILE '.bashrc' }
        $existing = ''
        if (Test-Path -LiteralPath $rc -PathType Leaf) { $existing = [IO.File]::ReadAllText($rc, (New-Object System.Text.UTF8Encoding($false))) }
        if ($existing.Contains('py3-shim-install begin')) {
            $result.bashrc = 'present'
        } else {
            $block = "# >>> py3-shim-install begin >>>`n" + 'export PATH="' + (ConvertTo-PosixDrivePath $shim) + ':$PATH"' + "`n# <<< py3-shim-install end <<<`n"
            $prefix = ''
            if ($existing.Length -gt 0 -and -not $existing.EndsWith("`n")) { $prefix = "`n" }
            [IO.File]::WriteAllText($rc, $existing + $prefix + $block, (New-Object System.Text.UTF8Encoding($false)))
            $result.bashrc = 'added'
        }
    }

    # 5. verify with Git Bash (python3 on the shim dir only, PYTHONHOME unset)
    $bash = Join-Path $env:ProgramFiles 'Git\bin\bash.exe'
    if (-not (Test-Path -LiteralPath $bash -PathType Leaf)) {
        $result.verified = 'skipped-no-git-bash'
        $result.ok = $true
    } else {
        $prevHome = $env:PYTHONHOME
        $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
        try {
            Remove-Item Env:\PYTHONHOME -ErrorAction SilentlyContinue
            $out = & $bash -c ("PATH='" + (ConvertTo-PosixDrivePath $shim) + "':" + '$PATH; python3 -c ' + "'print(40+2)'") 2>&1
        } finally {
            $ErrorActionPreference = $prev
            if ($null -ne $prevHome) { $env:PYTHONHOME = $prevHome }
        }
        $text = (@($out | ForEach-Object { "$_" }) -join "`n").Trim()
        if ($text -eq '42') { $result.verified = $true; $result.ok = $true }
        else { $result.reason = 'verify-failed'; $result.detail = $text }
    }
    Write-Output ($result | ConvertTo-Json -Compress)
    if (-not $result.ok) { exit 1 }
}

# -- git-fix-final-check -------------------------------------------------------------

function Do-GitFixFinalCheck {
    # One call, every repo: local porcelain count, local/NAS/upstream HEAD, NAS dirty count and the git-sync-branches
    # counts. Local side is plain git -C (no path conversion involved). Heads are read before git-sync-branches runs,
    # because that action aligns branches and would hide a difference this check exists to show.
    $names = @('agent-framework', 'agent-knowledge', 'agent-workspace', 'agent-space-rumi')
    if ($Repos) { $names = @($Repos -split '[,;]' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
    $root = if ($CloneRoot) { $CloneRoot } else { Join-Path $env:USERPROFILE '.claude' }
    $base = if ($RemoteBase) { Restore-MsysRemoteRoot -RemoteRoot $RemoteBase } else { '/home/jenkins' }
    $baseBranch = if ($Branch) { $Branch } else { 'master' }
    $mismatched = @()

    foreach ($name in $names) {
        $clone = Join-Path $root $name
        $remote = ($base.TrimEnd('/', '\') + '/' + $name)
        $reasons = @()
        $porcelain = ''; $localHead = ''; $nasHead = ''; $upHead = ''; $nasDirty = ''
        $bc = ''; $mc = ''; $xc = ''

        if (-not (Test-Path -LiteralPath (Join-Path $clone '.git'))) {
            $reasons += 'no-clone'
        } else {
            $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
            try {
                $porcelain = @(& git -C $clone status --porcelain 2>$null | Where-Object { $_ -ne '' }).Count
                $localHead = [string](& git -C $clone rev-parse HEAD 2>$null | Select-Object -Last 1)
            } finally { $ErrorActionPreference = $prev }
            if ($porcelain -gt 0) { $reasons += 'local-dirty' }

            $nas = Get-NasLeg -RemoteRoot $remote -Branch $baseBranch
            if (-not $nas.reachable) {
                $reasons += 'nas-unreachable'
            } else {
                $nasHead = $nas.head_sha; $upHead = $nas.upstream_sha; $nasDirty = @($nas.dirty_files).Count
                if ($nasDirty -gt 0) { $reasons += 'nas-dirty' }
                if (-not $localHead -or $localHead -ne $nasHead -or $nasHead -ne $upHead) { $reasons += 'head-mismatch' }

                $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
                try {
                    $childOut = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $PSCommandPath -Action git-sync-branches -RepoName $name -ClonePath $clone -RemoteRoot $remote -Branch $baseBranch 2>&1 | ForEach-Object { "$_" })
                } finally { $ErrorActionPreference = $prev }
                $jl = @($childOut | Where-Object { $_ -like '{*' }) | Select-Object -Last 1
                $bj = $null
                if ($jl) { try { $bj = $jl | ConvertFrom-Json } catch { $bj = $null } }
                if ($bj) {
                    $bc = [int]$bj.branch_count; $mc = [int]$bj.missing_count; $xc = [int]$bj.mismatch_count
                    if ($mc -gt 0 -or $xc -gt 0) { $reasons += 'branch-mismatch' }
                } else {
                    $reasons += 'branch-sync-failed'
                }
            }
        }

        $line = "REPO $name porcelain=$porcelain local=$localHead nas=$nasHead upstream=$upHead nas_dirty=$nasDirty branch_count=$bc missing_count=$mc mismatch_count=$xc"
        if ($reasons.Count -gt 0) { $line += ' reason=' + ($reasons -join ','); $mismatched += $name }
        Write-Output $line
    }

    $result = [ordered]@{ ok = ($mismatched.Count -eq 0); mismatched = @($mismatched) }
    Write-Output ($result | ConvertTo-Json -Compress)
    if ($mismatched.Count -gt 0) { exit 1 }
}

# -- describe ------------------------------------------------------------------------

function Do-Describe {
    $manifest = [ordered]@{
        name    = 'synology-agent-script'
        version = 'v1.15.0'
        actions = @(
            'describe',
            'skills-drift','skills-sync-folder','skills-add','skills-delete','skills-init','skills-show-config',
            'memory-read','memory-write','memory-list','memory-find','memory-update-index',
            'archive-move','executions-audit','guarded-replace',
            'git-sync-status','git-sync-ff','git-sync-test-merge','git-sync-upload-ahead','git-sync-branches',
            'git-archive-branches','git-snapshot-backup','git-delete-branches',
            'py3-shim-install','git-fix-final-check'
        )
    }
    Write-Output ($manifest | ConvertTo-Json -Compress)
}

# -- dispatch --------------------------------------------------------------------------

if ($RemoteRoot) { $RemoteRoot = Restore-MsysRemoteRoot -RemoteRoot $RemoteRoot }

switch ($Action) {
    'describe'           { Do-Describe; break }
    'skills-drift'       { Do-SkillsDrift; break }
    'skills-sync-folder' { Do-SkillsSyncFolder; break }
    'skills-add'         { Do-SkillsAdd; break }
    'skills-delete'      { Do-SkillsDelete; break }
    'skills-init'        { Do-SkillsInit; break }
    'skills-show-config' { Do-SkillsShowConfig; break }
    'memory-read'        { Do-MemoryRead; break }
    'memory-write'       { Do-MemoryWrite; break }
    'memory-list'        { Do-MemoryList; break }
    'memory-find'        { Do-MemoryFind; break }
    'memory-update-index'{ Do-MemoryUpdateIndex; break }
    'archive-move'       { Do-ArchiveMove; break }
    'executions-audit'   { Do-ExecutionsAudit; break }
    'guarded-replace'    { Do-GuardedReplace; break }
    'git-sync-status'    { Do-GitSyncStatus; break }
    'git-sync-ff'         { Do-GitSyncFf; break }
    'git-sync-test-merge' { Do-GitSyncTestMerge; break }
    'git-sync-upload-ahead' { Do-GitSyncUploadAhead; break }
    'git-sync-branches'     { Do-GitSyncBranches; break }
    'git-archive-branches'  { Do-GitArchiveBranches; break }
    'git-snapshot-backup'   { Do-GitSnapshotBackup; break }
    'git-delete-branches'   { Do-GitDeleteBranches; break }
    'py3-shim-install'      { Do-Py3ShimInstall; break }
    'git-fix-final-check'   { Do-GitFixFinalCheck; break }
}
