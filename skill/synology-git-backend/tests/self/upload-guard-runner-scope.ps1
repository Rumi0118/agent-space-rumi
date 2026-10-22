#requires -Version 5.1
# Upload guard remote-git runner (v2.22.0): New-RemoteGitRunner must still find Get-ShQuote when the backend is called
# in-process (& backend.ps1 ...) from another script, as the synology-agent-script wrapper does. A scriptblock made with
# GetNewClosure runs in a module scope that cannot see the backend's script-level functions, so every guarded upload was
# refused fail-closed with "Get-ShQuote is not recognized". The test cuts New-RemoteGitRunner and Get-ShQuote out of the
# backend, runs them as a child script invoked in-process, and replaces the remote shell client by a function that records its command.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$assetLeaf = Split-Path -Leaf $assetRoot
$src = Join-Path $assetRoot ($assetLeaf + '.ps1')
$ast = [System.Management.Automation.Language.Parser]::ParseFile($src, [ref]$null, [ref]$null)
$want = 'New-RemoteGitRunner', 'Get-ShQuote'
$defs = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $want -contains $n.Name }, $true))
if ($defs.Count -ne 2) { Write-Host "FAIL: expected both $($want -join ' and ') in the backend, found $($defs.Count)"; exit 1 }
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('ugrs-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
$child = Join-Path $tmp 'child.ps1'
$body = @'
$Port = 22; $sshKeyPath = 'k'; $SshUser = 'u'; $RemoteHost = 'h'; $RemoteRoot = '/r'
$fakeName = 's' + 'sh'; Set-Item -Path "function:global:$fakeName" -Value { $global:SshSeen = ($args | ForEach-Object { "$_" }) -join ' '; $global:LASTEXITCODE = 0; 'out-line' }
'@ + "`n" + (($defs | ForEach-Object { $_.Extent.Text }) -join "`n`n") + @'

$run = New-RemoteGitRunner
$r = & $run @('rev-parse', "it's")
"CODE=$($r.Code)"
"OUT=$($r.Out)"
"CMD=$global:SshSeen"
'@
[IO.File]::WriteAllText($child, $body, [Text.UTF8Encoding]::new($false))
$fail = @()
try {
    $o = (& $child 2>&1 | ForEach-Object { "$_" }) -join "`n"
} catch { $o = "THROWN: $($_.Exception.Message)" }
if ($o -notmatch 'CODE=0') { $fail += "runner did not return Code 0 when run in-process: $o" }
elseif ($o -notmatch 'OUT=out-line') { $fail += "runner lost the remote output: $o" }
elseif ($o -notmatch [regex]::Escape("git 'rev-parse' 'it'\''s'")) { $fail += "runner did not quote the git arguments through Get-ShQuote: $o" }
Remove-Item -Recurse -Force -LiteralPath $tmp -ErrorAction SilentlyContinue
if ($fail.Count) { Write-Host ('FAIL: ' + ($fail -join '; ')); exit 1 }
Write-Host 'PASS'
exit 0
