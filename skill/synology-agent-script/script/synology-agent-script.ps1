# synology-agent-script.ps1  v1.2.0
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
#   guarded-replace -LocalFile [-RulesJson | -RulesFile]

param(
    [Parameter(Mandatory)]
    [ValidateSet(
        'describe',
        'skills-drift','skills-sync-folder','skills-add','skills-delete','skills-init','skills-show-config',
        'memory-read','memory-write','memory-list','memory-find','memory-update-index',
        'archive-move','guarded-replace'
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
    [string]$JsonOut,

    # memory-* params
    [string]$FileName,
    [string]$Pattern,
    [string]$Slug,
    [string]$Line,

    # archive-move params
    [string]$LocalPath,
    [string]$DestShare,

    # guarded-replace params (inline JSON or a JSON file -- both accepted so a caller
    # with a short rule set is never forced to write a scratch file just to pass it in)
    [string]$RulesJson,
    [string]$RulesFile,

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
    return [string]([IO.File]::ReadAllText($target, [Text.Encoding]::UTF8)) | ConvertFrom-Json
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
    $common = @{
        RemoteHost = $cfg.remoteHost
        Port       = $cfg.port
        SshUser    = $cfg.sshUser
        SshKey     = $cfg.sshKey
        RemoteRoot = $cfg.remoteRoot
    }
    & $sgb @common @BackendArgs
    if ($LASTEXITCODE -ne 0) { throw "synology-git-backend failed (exit $LASTEXITCODE)" }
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
    $cfg = Get-Config -Path $ConfigPath
    $destRoot = if ($DestShare) { $DestShare } else { $cfg.archiveShareRoot }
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

# -- describe ------------------------------------------------------------------------

function Do-Describe {
    $manifest = [ordered]@{
        name    = 'synology-agent-script'
        version = 'v1.2.0'
        actions = @(
            'describe',
            'skills-drift','skills-sync-folder','skills-add','skills-delete','skills-init','skills-show-config',
            'memory-read','memory-write','memory-list','memory-find','memory-update-index',
            'archive-move','guarded-replace'
        )
    }
    Write-Output ($manifest | ConvertTo-Json -Compress)
}

# -- dispatch --------------------------------------------------------------------------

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
    'guarded-replace'    { Do-GuardedReplace; break }
}
